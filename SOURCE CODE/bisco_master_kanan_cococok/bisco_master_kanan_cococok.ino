/*
 * BISCO THREE INPUT V1.2 — FLEX MANUAL START
 * ESP32 #1: GATEWAY + MASTER FLEX KANAN
 * Arduino-ESP32 Core 3.x
 *
 * Input: BLE Flutter, VoiceRecognitionV3 UART2, flex kanan CD74HC4067
 * RX: flex kiri Master Kiri melalui ESP-NOW Unified Packet V3
 * TX: Slave kanan dan Slave kiri melalui ESP-NOW Unified Packet V3
 *
 * Wi-Fi: baemaxx / maxvers1 (2.4 GHz)
 * BLE: ProstheticESP32
 * Servo tidak tersambung ke board ini.
 */




#include <Arduino.h>
#include <WiFi.h>
#include <esp_now.h>
#include <esp_wifi.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include "VoiceRecognitionV3.h"
#include <math.h>
#include <string.h>




// ============================================================
// WIFI / BLE / VR3
// ============================================================
static const char *WIFI_SSID = "baemaxx";
static const char *WIFI_PASSWORD = "maxvers1";
static const char *BLE_NAME = "ProstheticESP32";
static const char *BLE_SERVICE_UUID = "12345678-1234-1234-1234-1234567890AB";
static const char *BLE_WRITE_UUID = "12345678-1234-1234-1234-1234567890AC";
// Status Gateway saja, bukan bukti penerimaan Slave atau posisi servo.
static const char *BLE_STATUS_UUID = "12345678-1234-1234-1234-1234567890AD";
BLECharacteristic *flexStatusChar = nullptr;




constexpr int VR_RX = 16;
constexpr int VR_TX = 17;
VR myVR(VR_RX, VR_TX);
uint8_t vrBuf[64] = {};




// ============================================================
// MAC SLAVE: nilai ini berasal dari Gateway BISCO v2.
// WAJIB verifikasi dengan MAC yang tampil di Serial Monitor slave.
// ============================================================
// MAC STA Master kiri terkonfirmasi; MAC Gateway sendiri 94:54:C5:AF:16:34.
const uint8_t MAC_MASTER_KIRI[6] = {0x8C, 0x94, 0xDF, 0x6C, 0xA3, 0x34};
uint8_t MAC_SLAVE_KANAN[6] = {0x28, 0x05, 0xA5, 0xC2, 0xA8, 0xE4};
uint8_t MAC_SLAVE_KIRI[6]  = {0x28, 0x05, 0xA5, 0xC2, 0xA8, 0x44};
uint8_t MAC_BROADCAST[6]   = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF};




// ============================================================
// BISCO UNIFIED PACKET V3 — 24 BYTE, SAMA DI 4 FIRMWARE
// ============================================================
constexpr uint32_t BISCO_MAGIC = 0xB15C2026UL;
constexpr uint8_t BISCO_VERSION = 3;




enum PacketType : uint8_t {
  PKT_BEACON = 1,
  PKT_MODE = 2,
  PKT_POSE = 3,
  PKT_FLEX_REPORT = 4,
  PKT_FLEX_OUTPUT = 5,
  PKT_HEARTBEAT = 6
};




enum RobotMode : uint8_t {
  MODE_STANDBY = 0,
  MODE_VR3 = 1,
  MODE_APP = 2,
  MODE_FLEX = 3
};




enum HandId : uint8_t {
  HAND_NONE = 0,
  HAND_RIGHT = 1,
  HAND_LEFT = 2,
  HAND_BOTH = 3
};




struct __attribute__((packed)) BiscoPacketV3 {
  uint32_t magic;
  uint8_t version;
  uint8_t type;
  uint8_t mode;
  uint8_t hand;
  uint32_t sequence;
  int16_t pose;
  int16_t angles[5];
};
static_assert(sizeof(BiscoPacketV3) == 24, "BiscoPacketV3 harus 24 byte");




// ============================================================
// FLEX RIGHT: KONFIGURASI ASLI MASTER V06-MUX.5
// ============================================================
constexpr uint8_t FLEX_N = 5;
constexpr uint8_t MUX_SIG = 35;
constexpr uint8_t MUX_S0 = 21;
constexpr uint8_t MUX_S1 = 22;
constexpr uint8_t MUX_S2 = 25;
constexpr uint8_t MUX_S3 = 26;
const uint8_t FLEX_CHANNELS[FLEX_N] = {11, 12, 13, 14, 15};
const char *FINGER_NAMES[FLEX_N] = {"JEMPOL", "TELUNJUK", "TENGAH", "MANIS", "KELINGKING"};
const int ADC_STRAIGHT[FLEX_N] = {1295, 1514, 1520, 1380, 1604};
const int ADC_BENT[FLEX_N] = {1200, 1382, 1445, 1210, 1390};
constexpr float BEND_THRESHOLD = 50.0f;
constexpr uint8_t CONFIRM_COUNT = 3;
constexpr int ANGLE_STRAIGHT = 10;
constexpr int ANGLE_BENT = 160;
constexpr uint32_t SERVO_CHANGE_DELAY_MS = 1500;
constexpr uint16_t MUX_SETTLE_US = 1000;
constexpr uint8_t MEDIAN_N = 5;
constexpr uint32_t READ_MS = 20;
constexpr uint32_t FLEX_SEND_MS = 40;
constexpr uint32_t FLEX_PRINT_MS = 1000;




int adcHistory[FLEX_N][MEDIAN_N] = {};
int adcRaw[FLEX_N] = {};
int adcFiltered[FLEX_N] = {};
uint8_t historyIndex = 0;




enum FingerState : uint8_t { FINGER_STRAIGHT = 0, FINGER_BENT = 1 };
FingerState detectedState[FLEX_N];
FingerState candidateState[FLEX_N];
uint8_t candidateCount[FLEX_N] = {};
float bendPercent[FLEX_N] = {};
FingerState outputState[FLEX_N];
FingerState pendingOutputState[FLEX_N];
bool outputPending[FLEX_N] = {};
uint32_t outputPendingSince[FLEX_N] = {};
int16_t rightFlexAngles[FLEX_N] = {10, 10, 10, 10, 10};




// ============================================================
// MODE / COMMUNICATION STATE
// ============================================================
uint8_t systemMode = MODE_STANDBY;
uint32_t txSequence = 0;
bool espNowReady = false;
bool espNowInitialized = false;
bool wifiWasConnected = false;
bool peerRightReady = false;
bool peerLeftReady = false;
bool broadcastPeerReady = false;
uint32_t lastWifiRetry = 0;
uint32_t lastEspRetry = 0;
uint32_t lastModeSync = 0;
uint32_t lastHeartbeat = 0;
uint32_t lastBeacon = 0;
uint32_t lastFlexSend = 0;
uint32_t lastFlexPrint = 0;
uint32_t flexModeStartMs = 0;
bool flexPrepared = false;   // selector FLEX, belum START
bool flexRequested = false;  // START eksplisit diterima; tunggu link/data
uint32_t flexPrepareMs = 0;
const char *flexFaultStatus = nullptr;
uint32_t lastFlexWaitLog = 0;
uint32_t flexTxRight = 0, flexTxLeft = 0;
volatile uint32_t txRadioOK = 0, txRadioFail = 0;
constexpr uint32_t WIFI_RETRY_MS = 5000;
constexpr uint32_t MODE_SYNC_MS = 1200;
constexpr uint32_t HEARTBEAT_MS = 150;
constexpr uint32_t BEACON_MS = 1000;
constexpr uint32_t LEFT_DATA_TIMEOUT_MS = 500;
constexpr uint32_t FLEX_START_TIMEOUT_MS = 8000;
constexpr uint32_t FLEX_RELEASE_WAIT_MS = 850;




portMUX_TYPE leftRxMux = portMUX_INITIALIZER_UNLOCKED;
BiscoPacketV3 latestLeftPacket = {};
bool leftPacketPending = false;
bool leftDataEverReceived = false;
uint32_t lastLeftPacketMs = 0;
uint32_t lastLeftSequence = 0;
bool leftSequenceValid = false;
bool leftMasterLocked = false;
uint8_t lockedLeftMasterMac[6] = {};
volatile uint32_t leftRxValid = 0;
volatile uint32_t leftRxRejected = 0;




// ============================================================
// BLE QUEUE
// ============================================================
constexpr uint8_t BLE_QUEUE_SIZE = 8;
constexpr uint8_t BLE_COMMAND_MAX = 40;
char bleQueue[BLE_QUEUE_SIZE][BLE_COMMAND_MAX] = {};
uint8_t bleReadIndex = 0;
uint8_t bleWriteIndex = 0;
portMUX_TYPE bleMux = portMUX_INITIALIZER_UNLOCKED;
volatile bool bleJustDisconnected = false;




bool enqueueBle(const char *cmd) {
  if (!cmd || !cmd[0]) return false;
  bool added = false;
  portENTER_CRITICAL(&bleMux);
  uint8_t next = (bleWriteIndex + 1) % BLE_QUEUE_SIZE;
  if (next != bleReadIndex) {
    strncpy(bleQueue[bleWriteIndex], cmd, BLE_COMMAND_MAX - 1);
    bleQueue[bleWriteIndex][BLE_COMMAND_MAX - 1] = '\0';
    bleWriteIndex = next;
    added = true;
  }
  portEXIT_CRITICAL(&bleMux);
  return added;
}




bool dequeueBle(char *dst) {
  bool found = false;
  portENTER_CRITICAL(&bleMux);
  if (bleReadIndex != bleWriteIndex) {
    memcpy(dst, bleQueue[bleReadIndex], BLE_COMMAND_MAX);
    bleReadIndex = (bleReadIndex + 1) % BLE_QUEUE_SIZE;
    found = true;
  }
  portEXIT_CRITICAL(&bleMux);
  return found;
}




class BiscoServerCallbacks : public BLEServerCallbacks {
  void onDisconnect(BLEServer *server) override {
    portENTER_CRITICAL(&bleMux);
    bleJustDisconnected = true;
    bleReadIndex = bleWriteIndex; // buang perintah tertunda sesi yang putus
    portEXIT_CRITICAL(&bleMux);
    BLEDevice::startAdvertising();
    Serial.println("[BLE] Flutter disconnect; advertising aktif kembali");
  }
};




class BiscoWriteCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic *characteristic) override {
    String value = characteristic->getValue();
    value.trim();
    if (!value.length()) return;
    if (value.length() >= BLE_COMMAND_MAX || !enqueueBle(value.c_str())) {
      Serial.println("[BLE] Command terlalu panjang / antrean penuh");
    }
  }
};




void setupBLE() {
  BLEDevice::init(BLE_NAME);
  BLEServer *server = BLEDevice::createServer();
  server->setCallbacks(new BiscoServerCallbacks());
  BLEService *service = server->createService(BLE_SERVICE_UUID);
  BLECharacteristic *writeChar = service->createCharacteristic(
    BLE_WRITE_UUID,
    BLECharacteristic::PROPERTY_WRITE | BLECharacteristic::PROPERTY_WRITE_NR
  );
  writeChar->setCallbacks(new BiscoWriteCallbacks());
  flexStatusChar = service->createCharacteristic(
    BLE_STATUS_UUID, BLECharacteristic::PROPERTY_READ
  );
  flexStatusChar->setValue(String("STANDBY"));
  service->start();
  BLEAdvertising *advert = BLEDevice::getAdvertising();
  advert->addServiceUUID(BLE_SERVICE_UUID);
  advert->setScanResponse(true);
  BLEDevice::startAdvertising();
  Serial.println("[BLE] ProstheticESP32 siap");
}




// ============================================================
// ESP-NOW HELPERS
// ============================================================
void fillPacket(BiscoPacketV3 &p, uint8_t type, uint8_t mode,
                uint8_t hand, int16_t pose, const int16_t *angles) {
  memset(&p, 0, sizeof(p));
  p.magic = BISCO_MAGIC;
  p.version = BISCO_VERSION;
  p.type = type;
  p.mode = mode;
  p.hand = hand;
  p.sequence = ++txSequence;
  p.pose = pose;
  if (angles) for (uint8_t i = 0; i < 5; ++i) p.angles[i] = angles[i];
}




bool addPeer(const uint8_t *mac, bool *readyFlag = nullptr);
bool addPeer(const uint8_t *mac, bool *readyFlag) {
  if (esp_now_is_peer_exist(mac)) {
    if (readyFlag) *readyFlag = true;
    return true;
  }
  esp_now_peer_info_t peer = {};
  memcpy(peer.peer_addr, mac, 6);
  peer.channel = 0; // ikuti channel AP yang sedang terhubung
  peer.ifidx = WIFI_IF_STA;
  peer.encrypt = false;
  bool ok = esp_now_add_peer(&peer) == ESP_OK;
  if (readyFlag) *readyFlag = ok;
  return ok;
}




bool sendPacket(const uint8_t *mac, uint8_t type, uint8_t mode,
                uint8_t hand, int16_t pose, const int16_t *angles = nullptr);
bool sendPacket(const uint8_t *mac, uint8_t type, uint8_t mode,
                uint8_t hand, int16_t pose, const int16_t *angles) {
  if (!espNowReady) return false;
  if (memcmp(mac, MAC_SLAVE_KANAN, 6) == 0 && !peerRightReady) return false;
  if (memcmp(mac, MAC_SLAVE_KIRI, 6) == 0 && !peerLeftReady) return false;
  if (memcmp(mac, MAC_BROADCAST, 6) == 0 && !broadcastPeerReady) return false;
  BiscoPacketV3 packet;
  fillPacket(packet, type, mode, hand, pose, angles);
  esp_err_t result = esp_now_send(mac, reinterpret_cast<const uint8_t *>(&packet), sizeof(packet));
  if (result != ESP_OK) {
    Serial.printf("[ESP-NOW] send enqueue error=%d type=%u\n", (int)result, type);
    return false;
  }
  return true;
}




void sendModeToSlaves() {
  sendPacket(MAC_SLAVE_KANAN, PKT_MODE, systemMode, HAND_NONE, -1);
  sendPacket(MAC_SLAVE_KIRI, PKT_MODE, systemMode, HAND_NONE, -1);
  lastModeSync = millis();
}




void sendBeacon() {
  if (!espNowReady || !broadcastPeerReady) return;
  sendPacket(MAC_BROADCAST, PKT_BEACON, systemMode, HAND_NONE, -1);
  lastBeacon = millis();
}




void sendHeartbeat() {
  if (!espNowReady) return;
  sendPacket(MAC_SLAVE_KANAN, PKT_HEARTBEAT, systemMode, HAND_NONE, -1);
  sendPacket(MAC_SLAVE_KIRI, PKT_HEARTBEAT, systemMode, HAND_NONE, -1);
  lastHeartbeat = millis();
}




void onEspNowSent(const wifi_tx_info_t *info, esp_now_send_status_t status) {
  (void)info;
  if (status == ESP_NOW_SEND_SUCCESS) ++txRadioOK;
  else ++txRadioFail;
}




void onEspNowRecv(const esp_now_recv_info_t *info, const uint8_t *data, int len) {
  if (!info || !info->src_addr || !data || len != (int)sizeof(BiscoPacketV3)) {
    leftRxRejected++;
    return;
  }
  BiscoPacketV3 packet;
  memcpy(&packet, data, sizeof(packet));
  if (memcmp(info->src_addr, MAC_MASTER_KIRI, 6) != 0 ||
      packet.magic != BISCO_MAGIC || packet.version != BISCO_VERSION ||
      packet.type != PKT_FLEX_REPORT || packet.hand != HAND_LEFT) {
    leftRxRejected++;
    return;
  }
  for (uint8_t i = 0; i < 5; ++i) {
    if (packet.angles[i] != ANGLE_STRAIGHT && packet.angles[i] != ANGLE_BENT) {
      leftRxRejected++;
      return;
    }
  }




  portENTER_CRITICAL(&leftRxMux);
  if (!leftMasterLocked) {
    memcpy(lockedLeftMasterMac, info->src_addr, 6);
    leftMasterLocked = true;
  } else if (memcmp(lockedLeftMasterMac, info->src_addr, 6) != 0) {
    portEXIT_CRITICAL(&leftRxMux);
    leftRxRejected++;
    return;
  }
  if (leftSequenceValid &&
      (uint32_t)(millis() - lastLeftPacketMs) > LEFT_DATA_TIMEOUT_MS) {
    leftSequenceValid = false; // izinkan sequence kembali dari 1 setelah master reboot
  }
  if (leftSequenceValid && (int32_t)(packet.sequence - lastLeftSequence) <= 0) {
    portEXIT_CRITICAL(&leftRxMux);
    leftRxRejected++;
    return;
  }
  lastLeftSequence = packet.sequence;
  leftSequenceValid = true;
  latestLeftPacket = packet;
  leftPacketPending = true;
  leftDataEverReceived = true;
  lastLeftPacketMs = millis();
  leftRxValid++;
  portEXIT_CRITICAL(&leftRxMux);
}




void setupESPNow() {
  if (WiFi.status() != WL_CONNECTED) return;
  if (!espNowInitialized) {
    esp_err_t result = esp_now_init();
    if (result != ESP_OK) {
      Serial.printf("[ESP-NOW] init gagal: %s\n", esp_err_to_name(result));
      return;
    }
    if (esp_now_register_recv_cb(onEspNowRecv) != ESP_OK ||
        esp_now_register_send_cb(onEspNowSent) != ESP_OK) {
      Serial.println("[ESP-NOW] register callback gagal");
      esp_now_deinit();
      return;
    }
    espNowInitialized = true;
  }
  peerRightReady = addPeer(MAC_SLAVE_KANAN);
  peerLeftReady = addPeer(MAC_SLAVE_KIRI);
  broadcastPeerReady = addPeer(MAC_BROADCAST);
  espNowReady = espNowInitialized;
  Serial.printf("[ESP-NOW] right=%s left=%s broadcast=%s ready=%s\n",
    peerRightReady ? "OK" : "FAIL", peerLeftReady ? "OK" : "FAIL",
    broadcastPeerReady ? "OK" : "FAIL", espNowReady ? "YES" : "NO");
}




// ============================================================
// FLEX PROCESSING — ALGORITMA V06 DIPERTAHANKAN
// ============================================================
void selectMuxChannel(uint8_t channel) {
  digitalWrite(MUX_S0, (channel >> 0) & 1);
  digitalWrite(MUX_S1, (channel >> 1) & 1);
  digitalWrite(MUX_S2, (channel >> 2) & 1);
  digitalWrite(MUX_S3, (channel >> 3) & 1);
}




int median3(int a, int b, int c) {
  if (a > b) { int t = a; a = b; b = t; }
  if (b > c) { int t = b; b = c; c = t; }
  if (a > b) { int t = a; a = b; b = t; }
  return b;
}




int median5(const int *src) {
  int a[5];
  for (int i = 0; i < 5; ++i) a[i] = src[i];
  for (int i = 1; i < 5; ++i) {
    int x = a[i], j = i - 1;
    while (j >= 0 && a[j] > x) { a[j + 1] = a[j]; --j; }
    a[j + 1] = x;
  }
  return a[2];
}




int readMux(uint8_t channel) {
  selectMuxChannel(channel);
  delayMicroseconds(MUX_SETTLE_US);
  (void)analogRead(MUX_SIG);
  delayMicroseconds(100);
  (void)analogRead(MUX_SIG);
  delayMicroseconds(100);
  return median3(analogRead(MUX_SIG), analogRead(MUX_SIG), analogRead(MUX_SIG));
}




float calculateBendPercent(uint8_t i, int adc) {
  float span = (float)ADC_BENT[i] - (float)ADC_STRAIGHT[i];
  if (fabsf(span) < 20.0f) return 0.0f;
  float value = ((float)adc - (float)ADC_STRAIGHT[i]) / span * 100.0f;
  return constrain(value, 0.0f, 100.0f);
}




void updateFingerState(uint8_t i, int adc) {
  bendPercent[i] = calculateBendPercent(i, adc);
  FingerState desired = bendPercent[i] >= BEND_THRESHOLD ? FINGER_BENT : FINGER_STRAIGHT;
  if (desired != detectedState[i]) {
    if (candidateState[i] != desired) {
      candidateState[i] = desired;
      candidateCount[i] = 1;
    } else if (candidateCount[i] < CONFIRM_COUNT) {
      candidateCount[i]++;
    }
    if (candidateCount[i] >= CONFIRM_COUNT) {
      detectedState[i] = desired;
      candidateCount[i] = 0;
    }
  } else {
    candidateState[i] = detectedState[i];
    candidateCount[i] = 0;
  }
}




void updateServoDelay(uint8_t i) {
  FingerState detected = detectedState[i];
  if (detected == outputState[i]) {
    outputPending[i] = false;
    return;
  }
  if (!outputPending[i] || pendingOutputState[i] != detected) {
    outputPending[i] = true;
    pendingOutputState[i] = detected;
    outputPendingSince[i] = millis();
    return;
  }
  if ((uint32_t)(millis() - outputPendingSince[i]) >= SERVO_CHANGE_DELAY_MS) {
    outputState[i] = pendingOutputState[i];
    outputPending[i] = false;
  }
}




void processRightFinger(uint8_t i) {
  adcRaw[i] = readMux(FLEX_CHANNELS[i]);
  adcHistory[i][historyIndex] = adcRaw[i];
  adcFiltered[i] = median5(adcHistory[i]);
  updateFingerState(i, adcFiltered[i]);
  updateServoDelay(i);
  rightFlexAngles[i] = outputState[i] == FINGER_STRAIGHT ? ANGLE_STRAIGHT : ANGLE_BENT;
}




void initializeRightFlex() {
  pinMode(MUX_S0, OUTPUT); pinMode(MUX_S1, OUTPUT);
  pinMode(MUX_S2, OUTPUT); pinMode(MUX_S3, OUTPUT);
  pinMode(MUX_SIG, INPUT);
  analogReadResolution(12);
  analogSetPinAttenuation(MUX_SIG, ADC_11db);
  for (uint8_t i = 0; i < FLEX_N; ++i) {
    int first = readMux(FLEX_CHANNELS[i]);
    adcRaw[i] = adcFiltered[i] = first;
    for (uint8_t k = 0; k < MEDIAN_N; ++k) adcHistory[i][k] = first;
    bendPercent[i] = calculateBendPercent(i, first);
    detectedState[i] = bendPercent[i] >= BEND_THRESHOLD ? FINGER_BENT : FINGER_STRAIGHT;
    candidateState[i] = detectedState[i];
    candidateCount[i] = 0;
    outputState[i] = FINGER_STRAIGHT; // posisi aman saat boot
    pendingOutputState[i] = detectedState[i];
    if (detectedState[i] == FINGER_BENT) {
      outputPending[i] = true;
      outputPendingSince[i] = millis();
    }
    rightFlexAngles[i] = ANGLE_STRAIGHT;
  }
  historyIndex = 0;
  Serial.println("[FLEX-R] MUX SIG GPIO35 | S0..S3 21,22,25,26 | C0-C4");
  Serial.println("[FLEX-R] Kalibrasi V06 kanan aktif; threshold 50%, debounce 3");
}




void serviceRightFlex() {
  static uint32_t lastRead = 0;
  uint32_t now = millis();
  if ((uint32_t)(now - lastRead) < READ_MS) return;
  lastRead = now;
  for (uint8_t i = 0; i < FLEX_N; ++i) processRightFinger(i);
  historyIndex = (historyIndex + 1) % MEDIAN_N;
}




void printRightFlex() {
  uint32_t now = millis();
  if (now - lastFlexPrint < FLEX_PRINT_MS) return;
  lastFlexPrint = now;
  Serial.println("\n========== FLEX RIGHT / GATEWAY ==========");
  for (uint8_t i = 0; i < FLEX_N; ++i) {
    uint32_t remain = 0;
    if (outputPending[i]) {
      uint32_t elapsed = now - outputPendingSince[i];
      remain = elapsed >= SERVO_CHANGE_DELAY_MS ? 0 : SERVO_CHANGE_DELAY_MS - elapsed;
    }
    Serial.printf("J%u %-10s C%u RAW:%4d MED:%4d BEND:%5.1f%% DETECT:%s OUT:%3d WAIT:%4lu\n",
      i + 1, FINGER_NAMES[i], FLEX_CHANNELS[i], adcRaw[i], adcFiltered[i], bendPercent[i],
      detectedState[i] == FINGER_STRAIGHT ? "LURUS" : "TEKUK",
      rightFlexAngles[i], (unsigned long)remain);
  }
  Serial.printf("MODE:%u WIFI:%s CH:%d ESPNOW:%s LEFT_RX:%lu LEFT_REJECT:%lu\n",
    systemMode, WiFi.status() == WL_CONNECTED ? "ON" : "OFF", WiFi.channel(),
    espNowReady ? "READY" : "WAIT", (unsigned long)leftRxValid, (unsigned long)leftRxRejected);
  bool leftSeen;
  uint32_t leftAge;
  portENTER_CRITICAL(&leftRxMux);
  leftSeen = leftDataEverReceived;
  leftAge = leftSeen ? (uint32_t)(millis() - lastLeftPacketMs) : 0;
  portEXIT_CRITICAL(&leftRxMux);
  Serial.printf("FLEX_REQUEST:%s LEFT_AGE_MS:%ld FLEX_TX_R:%lu FLEX_TX_L:%lu RADIO_OK:%lu RADIO_FAIL:%lu\n",
    flexRequested ? "WAIT_DATA" : flexPrepared ? "WAIT_START" : "NO", leftSeen ? (long)leftAge : -1L,
    (unsigned long)flexTxRight, (unsigned long)flexTxLeft,
    (unsigned long)txRadioOK, (unsigned long)txRadioFail);
  if (leftMasterLocked) {
    Serial.printf("MASTER KIRI MAC:%02X:%02X:%02X:%02X:%02X:%02X\n",
      lockedLeftMasterMac[0], lockedLeftMasterMac[1], lockedLeftMasterMac[2],
      lockedLeftMasterMac[3], lockedLeftMasterMac[4], lockedLeftMasterMac[5]);
  }
}




// ============================================================
// MODE + POSE ROUTING
// ============================================================
void switchMode(uint8_t next) {
  if (next > MODE_FLEX) return;
  flexPrepared = false;
  flexRequested = false;
  flexFaultStatus = nullptr;
  if (next != MODE_STANDBY && (WiFi.status() != WL_CONNECTED ||
      !espNowReady || !peerRightReady || !peerLeftReady)) {
    Serial.println("[BLOCK] ESP-NOW belum siap; pilih mode lagi setelah koneksi siap");
    return;
  }
  if (next == systemMode) {
    sendModeToSlaves();
    return;
  }
  systemMode = next;
  Serial.printf("[MODE] -> %s\n",
    next == MODE_STANDBY ? "STANDBY" : next == MODE_VR3 ? "VR3" : next == MODE_APP ? "APP" : "FLEX");
  sendModeToSlaves();
}




void sendPoseOne(const uint8_t *mac, int16_t pose, uint8_t hand) {
  sendPacket(mac, PKT_POSE, systemMode, hand, pose);
}




void executePose(String command, uint8_t sourceMode) {
  command.trim(); command.toUpperCase();
  if (systemMode != sourceMode || (systemMode != MODE_APP && systemMode != MODE_VR3)) {
    Serial.printf("[BLOCK] Pose %s ditolak pada mode %u\n", command.c_str(), systemMode);
    return;
  }
  if (command == "HOLD") {
    sendPoseOne(MAC_SLAVE_KANAN, 0, HAND_RIGHT);
    sendPoseOne(MAC_SLAVE_KIRI, 0, HAND_LEFT);
  } else if (command == "RELEASE") {
    sendPoseOne(MAC_SLAVE_KANAN, -1, HAND_RIGHT);
    sendPoseOne(MAC_SLAVE_KIRI, -1, HAND_LEFT);
  } else if (command.startsWith("RIGHT_")) {
    int n = command.substring(6).toInt();
    if (n < 1 || n > 5) return;
    sendPoseOne(MAC_SLAVE_KANAN, n, HAND_RIGHT);
    sendPoseOne(MAC_SLAVE_KIRI, 0, HAND_LEFT);
  } else if (command.startsWith("LEFT_")) {
    int n = command.substring(5).toInt();
    if (n < 1 || n > 5) return;
    sendPoseOne(MAC_SLAVE_KANAN, 0, HAND_RIGHT);
    sendPoseOne(MAC_SLAVE_KIRI, n + 10, HAND_LEFT);
  } else if (command.startsWith("BOTH_")) {
    int n = command.substring(5).toInt();
    if (n < 6 || n > 10) return;
    sendPoseOne(MAC_SLAVE_KANAN, n, HAND_RIGHT);
    sendPoseOne(MAC_SLAVE_KIRI, n, HAND_LEFT);
  } else {
    Serial.printf("[ERROR] Command tidak dikenal: %s\n", command.c_str());
    return;
  }
  Serial.printf("[POSE] %s\n", command.c_str());
}




// Memilih FLEX tidak memberi otorisasi gerakan. Boleh menunggu tanpa timeout.
void requestFlexMode() {
  switchMode(MODE_STANDBY);
  flexPrepared = true;
  flexPrepareMs = millis();
  Serial.println("[FLEX] PREPARE / WAIT_START; pakai sarung tangan; tekan START FLEX");
}




// START wajib eksplisit dan hanya berlaku setelah PREPARE.
void startFlexMode() {
  if (systemMode == MODE_FLEX || flexRequested) return; // idempotent
  if (!flexPrepared || systemMode != MODE_STANDBY) {
    Serial.println("[BLOCK] FLEX_START ditolak; pilih FLEX dahulu");
    return;
  }
  flexRequested = true;
  flexModeStartMs = millis();
  lastFlexWaitLog = 0;
  Serial.println("[FLEX] START diterima; validasi link dan data kiri");
}




void publishFlexStatus() {
  if (!flexStatusChar) return;
  const char *status = systemMode == MODE_FLEX ? "FLEX_ACTIVE" :
    flexRequested ? "FLEX_WAIT" :
    flexPrepared ? ((uint32_t)(millis() - flexPrepareMs) >= FLEX_RELEASE_WAIT_MS
      ? "FLEX_READY" : "FLEX_PREPARING") :
    flexFaultStatus ? flexFaultStatus :
    systemMode == MODE_APP ? "APP" : systemMode == MODE_VR3 ? "VR3" : "STANDBY";
  static const char *lastStatus = nullptr;
  if (!lastStatus || strcmp(status, lastStatus) != 0) {
    flexStatusChar->setValue(String(status));
    lastStatus = status;
    Serial.printf("[STATUS] %s\n", status);
  }
}




void serviceFlexOutput() {
  if (!flexRequested && systemMode != MODE_FLEX) return;
  bool leftFresh = false;
  int16_t leftAngles[5] = {10, 10, 10, 10, 10};
  // Ambil waktu di dalam lock: callback tidak bisa menulis timestamp
  // yang lebih baru daripada waktu pemeriksaan (unsigned underflow).
  portENTER_CRITICAL(&leftRxMux);
  leftFresh = leftDataEverReceived &&
    (uint32_t)(millis() - lastLeftPacketMs) <= LEFT_DATA_TIMEOUT_MS;
  for (uint8_t i = 0; i < 5; ++i) leftAngles[i] = latestLeftPacket.angles[i];
  leftPacketPending = false;
  portEXIT_CRITICAL(&leftRxMux);




  uint32_t now = millis();
  bool radioReady = WiFi.status() == WL_CONNECTED && espNowReady &&
                    peerRightReady && peerLeftReady;
  if (flexRequested) {
    uint32_t elapsed = now - flexModeStartMs;
    if (elapsed >= FLEX_START_TIMEOUT_MS) {
      switchMode(MODE_STANDBY);
      flexFaultStatus = "FLEX_TIMEOUT";
      Serial.println("[FLEX] START TIMEOUT; cek LEFT_RX, MAC, channel; siapkan ulang FLEX");
      return;
    }
    if (!radioReady || !leftFresh ||
        (uint32_t)(now - flexPrepareMs) < FLEX_RELEASE_WAIT_MS) {
      if ((uint32_t)(now - lastFlexWaitLog) >= 1000) {
        lastFlexWaitLog = now;
        Serial.printf("[FLEX] WAIT radio=%s left=%s elapsed=%lu ms\n",
          radioReady ? "OK" : "WAIT", leftFresh ? "OK" : "WAIT", (unsigned long)elapsed);
      }
      return;
    }
    switchMode(MODE_FLEX);
    if (systemMode != MODE_FLEX) return;
    Serial.println("[FLEX] ACTIVE; kirim target kanan dan kiri");
    now = millis();
  }
  if (!radioReady || !leftFresh) {
    Serial.println("[SAFETY] FLEX link/data kiri hilang; kedua tangan -> STANDBY; siapkan ulang FLEX");
    switchMode(MODE_STANDBY);
    flexFaultStatus = "FLEX_FAULT";
    return;
  }
  if ((uint32_t)(now - lastFlexSend) < FLEX_SEND_MS) return;
  lastFlexSend = now;
  if (sendPacket(MAC_SLAVE_KANAN, PKT_FLEX_OUTPUT, MODE_FLEX, HAND_RIGHT, -1, rightFlexAngles)) ++flexTxRight;
  if (sendPacket(MAC_SLAVE_KIRI, PKT_FLEX_OUTPUT, MODE_FLEX, HAND_LEFT, -1, leftAngles)) ++flexTxLeft;
}




// ============================================================
// VOICE RECOGNITION V3 — GROUPED VOICE BANK V2 (17 RECORD)
// ============================================================
// Record mengikuti sketch BISCO VR3 SAMPLE TRAIN V2:
// 0=GENGGAM, 1=LEPAS, 2=KANAN, 3=KIRI, 4=KEDUANYA,
// 5=BANK SATU, 6..10=SATU..LIMA,
// 11=BANK DUA, 12..16=ENAM..SEPULUH.
// Setiap bank berisi maksimal 7 record sesuai kapasitas VR3.

enum HandMode : uint8_t {
  HAND_RIGHT_MODE = 0,
  HAND_LEFT_MODE = 1,
  HAND_BOTH_MODE = 2
};

enum VoiceBank : uint8_t {
  VR_BANK_SELECTOR = 0,
  VR_BANK_NUMBER_1 = 1,
  VR_BANK_NUMBER_2 = 2
};

HandMode handMode = HAND_RIGHT_MODE;
VoiceBank activeVoiceBank = VR_BANK_SELECTOR;
VoiceBank requestedVoiceBank = VR_BANK_SELECTOR;
uint8_t records[7] = {};
bool bankReady = false;

enum VrLoadState : uint8_t {
  VR_IDLE,
  VR_WAIT_AFTER_CLEAR
};

VrLoadState vrLoadState = VR_IDLE;
uint32_t clearAtMs = 0;
uint32_t lastVRActionMs = 0;
constexpr uint32_t VR_SETTLE_MS = 100;
constexpr uint32_t VR_COOLDOWN_MS = 1200;

// Tiga susunan record ini HARUS sama dengan sketch training V2.
const uint8_t VR_SELECTOR_RECORDS[7] = {
  0, 1, 2, 3, 4, 5, 11
};

const uint8_t VR_NUMBER_BANK_1_RECORDS[7] = {
  0, 1, 6, 7, 8, 9, 10
};

const uint8_t VR_NUMBER_BANK_2_RECORDS[7] = {
  0, 1, 12, 13, 14, 15, 16
};

const char *voiceBankName(uint8_t bank) {
  switch (bank) {
    case VR_BANK_SELECTOR: return "SELECTOR";
    case VR_BANK_NUMBER_1: return "NUMBER BANK 1 (ANGKA 1-5)";
    case VR_BANK_NUMBER_2: return "NUMBER BANK 2 (ANGKA 6-10)";
    default: return "UNKNOWN";
  }
}

void requestVRBank(uint8_t bank) {
  if (bank > VR_BANK_NUMBER_2) {
    Serial.printf("[VR3] Bank tidak valid: %u\n", bank);
    return;
  }

  bankReady = false;
  requestedVoiceBank = static_cast<VoiceBank>(bank);

  int result = myVR.clear();
  if (result != 0) {
    Serial.printf("[VR3] clear warning=%d\n", result);
  }

  clearAtMs = millis();
  vrLoadState = VR_WAIT_AFTER_CLEAR;

  Serial.printf("[VR3] Memuat %s...\n", voiceBankName(bank));
}

void serviceVRLoader() {
  if (vrLoadState != VR_WAIT_AFTER_CLEAR) return;
  if ((uint32_t)(millis() - clearAtMs) < VR_SETTLE_MS) return;

  const uint8_t *sourceRecords = nullptr;

  switch (requestedVoiceBank) {
    case VR_BANK_SELECTOR:
      sourceRecords = VR_SELECTOR_RECORDS;
      break;

    case VR_BANK_NUMBER_1:
      sourceRecords = VR_NUMBER_BANK_1_RECORDS;
      break;

    case VR_BANK_NUMBER_2:
      sourceRecords = VR_NUMBER_BANK_2_RECORDS;
      break;

    default:
      vrLoadState = VR_IDLE;
      Serial.println("[VR3] ERROR: bank request tidak dikenal");
      return;
  }

  for (uint8_t i = 0; i < 7; ++i) {
    records[i] = sourceRecords[i];
  }

  memset(vrBuf, 0, sizeof(vrBuf));
  int result = myVR.load(records, 7, vrBuf);

  vrLoadState = VR_IDLE;
  bankReady = result >= 0;

  if (bankReady) {
    activeVoiceBank = requestedVoiceBank;
  }

  lastVRActionMs = millis();

  Serial.printf(
    "[VR3] LOAD %s | result=%d | %s\n",
    voiceBankName(requestedVoiceBank),
    result,
    bankReady ? "READY" : "FAILED"
  );

  if (bankReady) {
    Serial.print("[VR3] Active records: ");
    for (uint8_t i = 0; i < 7; ++i) {
      Serial.printf("%u%s", records[i], i == 6 ? "\n" : ", ");
    }
  }
}

void setVoiceHandMode(uint8_t hand) {
  if (hand > HAND_BOTH_MODE) return;

  handMode = static_cast<HandMode>(hand);

  const char *handName =
    hand == HAND_RIGHT_MODE ? "KANAN" :
    hand == HAND_LEFT_MODE ? "KIRI" : "KEDUANYA";

  Serial.printf("[VR3] Pilihan tangan: %s\n", handName);

  if (hand == HAND_BOTH_MODE) {
    Serial.println("[VR3] Selanjutnya ucapkan BANK DUA untuk angka 6-10.");
  } else {
    Serial.println("[VR3] Selanjutnya ucapkan BANK SATU untuk angka 1-5.");
  }
}

void selectNumberBank(uint8_t bank) {
  if (bank == VR_BANK_NUMBER_1) {
    if (handMode == HAND_BOTH_MODE) {
      Serial.println("[VR3] BANK SATU ditolak: pilih KANAN atau KIRI dahulu.");
      return;
    }
    requestVRBank(VR_BANK_NUMBER_1);
    return;
  }

  if (bank == VR_BANK_NUMBER_2) {
    if (handMode != HAND_BOTH_MODE) {
      Serial.println("[VR3] BANK DUA ditolak: ucapkan KEDUANYA dahulu.");
      return;
    }
    requestVRBank(VR_BANK_NUMBER_2);
    return;
  }
}

void returnToSelectorBank() {
  if (activeVoiceBank != VR_BANK_SELECTOR ||
      requestedVoiceBank != VR_BANK_SELECTOR) {
    Serial.println("[VR3] Angka selesai; kembali ke SELECTOR BANK.");
    requestVRBank(VR_BANK_SELECTOR);
  }
}

void processVRRecord(uint8_t record) {
  // HOLD dan RELEASE selalu tersedia di ketiga bank.
  if (record == 0) {
    executePose("HOLD", MODE_VR3);
    return;
  }

  if (record == 1) {
    executePose("RELEASE", MODE_VR3);
    return;
  }

  // Pada Selector Bank: pilih tangan atau pilih kelompok angka.
  if (activeVoiceBank == VR_BANK_SELECTOR) {
    if (record == 2) {
      setVoiceHandMode(HAND_RIGHT_MODE);
      return;
    }

    if (record == 3) {
      setVoiceHandMode(HAND_LEFT_MODE);
      return;
    }

    if (record == 4) {
      setVoiceHandMode(HAND_BOTH_MODE);
      return;
    }

    if (record == 5) {
      selectNumberBank(VR_BANK_NUMBER_1);
      return;
    }

    if (record == 11) {
      selectNumberBank(VR_BANK_NUMBER_2);
      return;
    }

    Serial.printf("[VR3] Record %u tidak digunakan di SELECTOR BANK\n", record);
    return;
  }

  // Number Bank 1: angka 1-5 untuk tangan kanan atau kiri.
  if (activeVoiceBank == VR_BANK_NUMBER_1) {
    if (record >= 6 && record <= 10) {
      int number = record - 5;

      if (handMode == HAND_RIGHT_MODE) {
        executePose("RIGHT_" + String(number), MODE_VR3);
      } else if (handMode == HAND_LEFT_MODE) {
        executePose("LEFT_" + String(number), MODE_VR3);
      } else {
        Serial.println("[VR3] Angka 1-5 perlu pilihan KANAN atau KIRI.");
      }

      returnToSelectorBank();
      return;
    }

    Serial.printf("[VR3] Record %u bukan angka di NUMBER BANK 1\n", record);
    return;
  }

  // Number Bank 2: angka 6-10 untuk kedua tangan.
  if (activeVoiceBank == VR_BANK_NUMBER_2) {
    if (record >= 12 && record <= 16) {
      int number = record - 6;

      if (handMode == HAND_BOTH_MODE) {
        executePose("BOTH_" + String(number), MODE_VR3);
      } else {
        Serial.println("[VR3] Angka 6-10 perlu pilihan KEDUANYA.");
      }

      returnToSelectorBank();
      return;
    }

    Serial.printf("[VR3] Record %u bukan angka di NUMBER BANK 2\n", record);
    return;
  }
}

void serviceVR3() {
  if (systemMode != MODE_VR3) return;

  serviceVRLoader();

  if (!bankReady || vrLoadState != VR_IDLE) return;
  if ((uint32_t)(millis() - lastVRActionMs) < VR_COOLDOWN_MS) return;

  int result = myVR.recognize(vrBuf, 50);

  if (result > 0) {
    lastVRActionMs = millis();
    Serial.printf(
      "[VR3] bank=%s record=%u\n",
      voiceBankName(activeVoiceBank),
      vrBuf[1]
    );
    processVRRecord(vrBuf[1]);
  }
}




// ============================================================
// COMMAND INPUT (BLE + SERIAL DEBUG)
// ============================================================
void acceptCommand(String command, bool fromBLE) {
  command.trim(); command.toUpperCase();
  Serial.printf("[%s] %s\n", fromBLE ? "BLE" : "SERIAL", command.c_str());
  if (command == "MODE_STANDBY") { switchMode(MODE_STANDBY); return; }
  if (command == "MODE_VR3") {
    bool changed = systemMode != MODE_VR3;
    switchMode(MODE_VR3);
    if (changed && systemMode == MODE_VR3) {
      handMode = HAND_RIGHT_MODE;
      activeVoiceBank = VR_BANK_SELECTOR;
      requestedVoiceBank = VR_BANK_SELECTOR;
      requestVRBank(VR_BANK_SELECTOR);
      Serial.println("[VR3] Mode aktif; mulai dari SELECTOR BANK.");
    }
    return;
  }
  if (command == "MODE_APP") { switchMode(MODE_APP); return; }
  // MODE_FLEX lama juga hanya persiapan: aplikasi lama tidak auto-start.
  if (command == "MODE_FLEX_PREPARE" || command == "MODE_FLEX") {
    requestFlexMode(); return;
  }
  if (command == "FLEX_START") { startFlexMode(); return; }
  // STOP membatalkan START/pending, meminta release, kembali persiapan.
  if (command == "FLEX_STOP") { requestFlexMode(); return; }
  if (fromBLE && systemMode != MODE_APP) {
    Serial.println("[BLOCK] Pose BLE hanya diterima pada MODE_APP");
    return;
  }
  executePose(command, fromBLE ? MODE_APP : systemMode);
}




char serialCommand[BLE_COMMAND_MAX] = {};
uint8_t serialLength = 0;
void serviceSerial() {
  while (Serial.available()) {
    char c = (char)Serial.read();
    if (c == '\n' || c == '\r') {
      if (serialLength) {
        serialCommand[serialLength] = '\0';
        acceptCommand(String(serialCommand), false);
        serialLength = 0;
      }
    } else if (serialLength < BLE_COMMAND_MAX - 1) serialCommand[serialLength++] = c;
    else serialLength = 0;
  }
}




// ============================================================
// SETUP / LOOP
// ============================================================
void setup() {
  Serial.begin(115200);
  delay(200);
  Serial.println("\n=== BISCO V1.2 + VR3 GROUPED BANK V2 | GATEWAY + MASTER KANAN ===");
  initializeRightFlex();




  WiFi.mode(WIFI_STA);
  WiFi.setSleep(false);
  WiFi.setAutoReconnect(true);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.printf("[WIFI] SSID=%s | STA MAC=%s\n", WIFI_SSID, WiFi.macAddress().c_str());




  setupBLE();
  Serial2.begin(9600, SERIAL_8N1, VR_RX, VR_TX);
  myVR.begin(9600);
  Serial.println("[VR3] UART2 GPIO16/17 @9600");
  Serial.println("[BOOT] MODE_STANDBY; receiver akan RELEASE lalu torque OFF");
}




void serviceBleDisconnect() {
  portENTER_CRITICAL(&bleMux);
  bool disconnected = bleJustDisconnected;
  bleJustDisconnected = false;
  portEXIT_CRITICAL(&bleMux);
  if (disconnected && (systemMode == MODE_APP || systemMode == MODE_FLEX ||
                       flexPrepared || flexRequested)) {
    Serial.println("[SAFETY] BLE putus saat APP / FLEX -> STANDBY; START dibatalkan");
    switchMode(MODE_STANDBY);
  }
}




void loop() {
  uint32_t now = millis();




  serviceBleDisconnect();
  char pending[BLE_COMMAND_MAX];
  while (dequeueBle(pending)) {
    acceptCommand(String(pending), true);
    serviceBleDisconnect();
  }




  serviceSerial();
  serviceVR3();
  serviceRightFlex();




  if (WiFi.status() == WL_CONNECTED) {
    if (!wifiWasConnected) {
      wifiWasConnected = true;
      Serial.printf("[WIFI] CONNECTED IP=%s CHANNEL=%d MAC=%s\n",
        WiFi.localIP().toString().c_str(), WiFi.channel(), WiFi.macAddress().c_str());
      setupESPNow();
    }
    if ((!espNowReady || !peerRightReady || !peerLeftReady || !broadcastPeerReady) &&
        (uint32_t)(now - lastEspRetry) >= 1000) {
      lastEspRetry = now;
      setupESPNow();
    }
  } else {
    if (wifiWasConnected) {
      wifiWasConnected = false;
      if (espNowInitialized) {
        esp_now_deinit();
        espNowInitialized = false;
      }
      espNowReady = peerRightReady = peerLeftReady = broadcastPeerReady = false;
      systemMode = MODE_STANDBY;
      flexPrepared = false;
      flexRequested = false;
      flexFaultStatus = "FLEX_FAULT";
      portENTER_CRITICAL(&leftRxMux);
      leftDataEverReceived = leftPacketPending = leftSequenceValid = false;
      portEXIT_CRITICAL(&leftRxMux);
      Serial.println("[WIFI] DISCONNECTED; STANDBY, pilih ulang mode setelah reconnect");
    }
    if ((uint32_t)(now - lastWifiRetry) >= WIFI_RETRY_MS) {
      lastWifiRetry = now;
      WiFi.reconnect();
    }
  }




  now = millis();
  if (espNowReady) {
    if ((uint32_t)(now - lastHeartbeat) >= HEARTBEAT_MS) sendHeartbeat();
    if ((uint32_t)(now - lastModeSync) >= MODE_SYNC_MS) sendModeToSlaves();
    if ((uint32_t)(now - lastBeacon) >= BEACON_MS) sendBeacon();
  }
  serviceBleDisconnect();
  serviceFlexOutput(); // hanya sesudah START eksplisit
  publishFlexStatus();




  printRightFlex();
}









