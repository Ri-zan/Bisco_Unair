/*
 * BISCO THREE INPUT V1
 * ESP32 #3: MASTER FLEX KIRI
 * Arduino-ESP32 Core 3.x
 *
 * Membaca flex kiri menggunakan kalibrasi V06-MUX.5.
 * Unicast langsung ke MAC Gateway yang terkonfirmasi, tanpa menunggu beacon.
 * Master kiri TIDAK mengirim langsung ke Slave kiri.
 *
 * Wi-Fi: baemaxx / maxvers1 (2.4 GHz)
 */


#include <Arduino.h>
#include <WiFi.h>
#include <esp_now.h>
#include <esp_wifi.h>
#include <math.h>
#include <string.h>


static const char *WIFI_SSID = "Jemboat";
static const char *WIFI_PASSWORD = "ilhamkaep";


constexpr uint32_t BISCO_MAGIC = 0xB15C2026UL;
constexpr uint8_t BISCO_VERSION = 3;
enum PacketType : uint8_t { PKT_BEACON = 1, PKT_MODE = 2, PKT_POSE = 3, PKT_FLEX_REPORT = 4, PKT_FLEX_OUTPUT = 5, PKT_HEARTBEAT = 6 };
enum RobotMode : uint8_t { MODE_STANDBY = 0, MODE_VR3 = 1, MODE_APP = 2, MODE_FLEX = 3 };
enum HandId : uint8_t { HAND_NONE = 0, HAND_RIGHT = 1, HAND_LEFT = 2, HAND_BOTH = 3 };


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
// MUX KIRI — KALIBRASI FINAL V06
// ============================================================
constexpr uint8_t N = 5;
constexpr uint8_t MUX_SIG = 35;
constexpr uint8_t MUX_S0 = 21;
constexpr uint8_t MUX_S1 = 22;
constexpr uint8_t MUX_S2 = 25;
constexpr uint8_t MUX_S3 = 26;
const uint8_t FLEX_CHANNELS[N] = {15, 14, 13, 12, 11}; // Kelingking = C7
const char *NAMA_JARI[N] = {"JEMPOL", "TELUNJUK", "TENGAH", "MANIS", "KELINGKING"};
const int adcLurus[N] = {1616, 1451, 1500, 1501, 1600};
const int adcTekuk[N] = {1565, 1239, 1347, 1409, 828};
constexpr float BEND_THRESHOLD = 50.0f;
constexpr uint8_t CONFIRM_COUNT = 3;
constexpr int ANGLE_LURUS = 10;
constexpr int ANGLE_TEKUK = 160;
constexpr uint32_t SERVO_CHANGE_DELAY_MS = 1500;
constexpr uint8_t MEDIAN_N = 5;
constexpr uint32_t READ_MS = 20;
constexpr uint32_t SEND_MS = 40;
constexpr uint32_t PRINT_MS = 1000;
constexpr uint32_t WIFI_RETRY_MS = 10000;
constexpr uint32_t ESPNOW_RETRY_MS = 1000;
constexpr uint16_t MUX_SETTLE_US = 1000;


int hist[N][MEDIAN_N] = {};
int adcRaw[N] = {};
int adcMed[N] = {};
uint8_t histIndex = 0;


enum FingerState : uint8_t { LURUS = 0, TEKUK = 1 };
FingerState stateJari[N];
FingerState candidateState[N];
uint8_t candidateCount[N] = {};
float bendPercent[N] = {};
FingerState servoState[N];
FingerState pendingServoState[N];
bool servoPending[N] = {};
uint32_t servoPendingSince[N] = {};
int16_t servoAngles[N] = {10, 10, 10, 10, 10};


// ============================================================
// ESP-NOW GATEWAY DISCOVERY
// ============================================================
const uint8_t MAC_GATEWAY[6] = {0x94, 0x54, 0xC5, 0xAF, 0x16, 0x34};
// MAC STA board ini: 8C:94:DF:6C:A3:34.
bool gatewayPeerAdded = false;
bool espNowReady = false;
bool espNowInitialized = false;
bool wifiWasConnected = false;
uint32_t txSequence = 0;
volatile bool txBusy = false;
volatile uint32_t txOK = 0;
volatile uint32_t txFail = 0;
uint32_t txQueueFail = 0;
uint32_t tRead = 0;
uint32_t tSend = 0;
uint32_t tPrint = 0;
uint32_t tWifiRetry = 0;
uint32_t tEspRetry = 0;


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


int readMux(uint8_t channel) {
  selectMuxChannel(channel);
  delayMicroseconds(MUX_SETTLE_US);
  (void)analogRead(MUX_SIG);
  delayMicroseconds(100);
  (void)analogRead(MUX_SIG);
  delayMicroseconds(100);
  int a = analogRead(MUX_SIG);
  int b = analogRead(MUX_SIG);
  int c = analogRead(MUX_SIG);
  return median3(a, b, c);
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


float calculateBendPercent(uint8_t i, int adc) {
  float span = (float)adcTekuk[i] - (float)adcLurus[i];
  if (fabsf(span) < 20.0f) return 0.0f;
  float value = ((float)adc - (float)adcLurus[i]) / span * 100.0f;
  return constrain(value, 0.0f, 100.0f);
}


void updateFingerState(uint8_t i, int adc) {
  bendPercent[i] = calculateBendPercent(i, adc);
  FingerState desired = bendPercent[i] >= BEND_THRESHOLD ? TEKUK : LURUS;
  if (desired != stateJari[i]) {
    if (candidateState[i] != desired) {
      candidateState[i] = desired;
      candidateCount[i] = 1;
    } else if (candidateCount[i] < CONFIRM_COUNT) {
      candidateCount[i]++;
    }
    if (candidateCount[i] >= CONFIRM_COUNT) {
      stateJari[i] = desired;
      candidateCount[i] = 0;
    }
  } else {
    candidateState[i] = stateJari[i];
    candidateCount[i] = 0;
  }
}


void updateServoDelay(uint8_t i) {
  FingerState detected = stateJari[i];
  if (detected == servoState[i]) {
    servoPending[i] = false;
    return;
  }
  if (!servoPending[i] || pendingServoState[i] != detected) {
    servoPending[i] = true;
    pendingServoState[i] = detected;
    servoPendingSince[i] = millis();
    return;
  }
  if ((uint32_t)(millis() - servoPendingSince[i]) >= SERVO_CHANGE_DELAY_MS) {
    servoState[i] = pendingServoState[i];
    servoPending[i] = false;
  }
}


void processFinger(uint8_t i) {
  adcRaw[i] = readMux(FLEX_CHANNELS[i]);
  hist[i][histIndex] = adcRaw[i];
  adcMed[i] = median5(hist[i]);
  updateFingerState(i, adcMed[i]);
  updateServoDelay(i);
  servoAngles[i] = servoState[i] == LURUS ? ANGLE_LURUS : ANGLE_TEKUK;
}


void initializeFlex() {
  pinMode(MUX_S0, OUTPUT); pinMode(MUX_S1, OUTPUT);
  pinMode(MUX_S2, OUTPUT); pinMode(MUX_S3, OUTPUT);
  pinMode(MUX_SIG, INPUT);
  analogReadResolution(12);
  analogSetPinAttenuation(MUX_SIG, ADC_11db);
  for (uint8_t i = 0; i < N; ++i) {
    int first = readMux(FLEX_CHANNELS[i]);
    adcRaw[i] = adcMed[i] = first;
    for (uint8_t k = 0; k < MEDIAN_N; ++k) hist[i][k] = first;
    bendPercent[i] = calculateBendPercent(i, first);
    stateJari[i] = bendPercent[i] >= BEND_THRESHOLD ? TEKUK : LURUS;
    candidateState[i] = stateJari[i];
    candidateCount[i] = 0;
    servoState[i] = LURUS; // posisi output aman saat boot
    pendingServoState[i] = stateJari[i];
    if (stateJari[i] == TEKUK) {
      servoPending[i] = true;
      servoPendingSince[i] = millis();
    }
    servoAngles[i] = ANGLE_LURUS;
  }
  histIndex = 0;
}


void onSent(const wifi_tx_info_t *info, esp_now_send_status_t status) {
  (void)info;
  if (status == ESP_NOW_SEND_SUCCESS) txOK++;
  else txFail++;
  txBusy = false;
}


bool addGatewayPeer() {
  if (esp_now_is_peer_exist(MAC_GATEWAY)) return true;
  esp_now_peer_info_t peer = {};
  memcpy(peer.peer_addr, MAC_GATEWAY, 6);
  peer.channel = 0;
  peer.ifidx = WIFI_IF_STA;
  peer.encrypt = false;
  esp_err_t result = esp_now_add_peer(&peer);
  if (result != ESP_OK) Serial.printf("[ESP-NOW] add peer error=%d\n", (int)result);
  return result == ESP_OK;
}


void startESPNow() {
  if (espNowReady || WiFi.status() != WL_CONNECTED) return;
  if (!espNowInitialized) {
    if (esp_now_init() != ESP_OK) {
      Serial.println("[ESP-NOW] init gagal");
      return;
    }
    if (esp_now_register_send_cb(onSent) != ESP_OK) {
      esp_now_deinit();
      Serial.println("[ESP-NOW] send callback gagal");
      return;
    }
    espNowInitialized = true;
  }
  gatewayPeerAdded = addGatewayPeer();
  espNowReady = gatewayPeerAdded;
  Serial.printf("[ESP-NOW] GATEWAY PEER:%s | direct 94:54:C5:AF:16:34\n",
    gatewayPeerAdded ? "OK" : "FAIL");
}


void sendFlexPacket() {
  if (!espNowReady || !gatewayPeerAdded || txBusy) return;
  BiscoPacketV3 p = {};
  p.magic = BISCO_MAGIC;
  p.version = BISCO_VERSION;
  p.type = PKT_FLEX_REPORT;
  p.mode = MODE_STANDBY; // laporan sensor selalu dikirim; mode ditentukan Gateway
  p.hand = HAND_LEFT;
  p.sequence = ++txSequence;
  p.pose = -1;
  for (uint8_t i = 0; i < N; ++i) p.angles[i] = servoAngles[i];
  txBusy = true;
  esp_err_t result = esp_now_send(MAC_GATEWAY, reinterpret_cast<const uint8_t *>(&p), sizeof(p));
  if (result != ESP_OK) {
    txBusy = false;
    txQueueFail++;
  }
}


void printData() {
  uint32_t now = millis();
  if (now - tPrint < PRINT_MS) return;
  tPrint = now;
  Serial.println("\n========== BISCO MASTER FLEX KIRI V1 ==========");
  for (uint8_t i = 0; i < N; ++i) {
    uint32_t remaining = 0;
    if (servoPending[i]) {
      uint32_t elapsed = now - servoPendingSince[i];
      remaining = elapsed >= SERVO_CHANGE_DELAY_MS ? 0 : SERVO_CHANGE_DELAY_MS - elapsed;
    }
    Serial.printf("J%u %-10s C%u RAW:%4d MED:%4d BEND:%5.1f%% DETECT:%-5s OUT:%3d WAIT:%4lu ms\n",
      i + 1, NAMA_JARI[i], FLEX_CHANNELS[i], adcRaw[i], adcMed[i], bendPercent[i],
      stateJari[i] == LURUS ? "LURUS" : "TEKUK", servoAngles[i], (unsigned long)remaining);
  }
  Serial.printf("WIFI:%s CH:%d ESPNOW:%s GATEWAY:%s SEQ:%lu TX_OK:%lu TX_FAIL:%lu QUEUE_FAIL:%lu\n",
    WiFi.status() == WL_CONNECTED ? "ON" : "OFF", WiFi.channel(), espNowReady ? "READY" : "WAIT",
    gatewayPeerAdded ? "PEER_OK" : "PEER_WAIT", (unsigned long)txSequence,
    (unsigned long)txOK, (unsigned long)txFail, (unsigned long)txQueueFail);
  Serial.println("CHANNEL: C0 C1 C2 C3 C7 | THRESHOLD:50% | FILTER:MEDIAN-3+MEDIAN-5 | DEBOUNCE:3 | DELAY:1500ms");
  Serial.println("================================================");
}


void setup() {
  Serial.begin(115200);
  delay(200);
  initializeFlex();
  WiFi.mode(WIFI_STA);
  WiFi.setSleep(false);
  WiFi.setAutoReconnect(true);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  tRead = tSend = tPrint = tWifiRetry = tEspRetry = millis();
  Serial.println("\n=== BISCO THREE INPUT V1 | MASTER FLEX KIRI ===");
  Serial.printf("[WIFI] SSID=%s | STA MAC=%s\n", WIFI_SSID, WiFi.macAddress().c_str());
  Serial.println("[MUX] SIG=GPIO35 S0=21 S1=22 S2=25 S3=26");
  Serial.println("[MUX] CHANNEL: C0 C1 C2 C3 C7 (KELINGKING C7)");
  Serial.println("[CAL] Kiri V06 dipertahankan; threshold 50%, debounce 3, delay 1500ms");
}


void loop() {
  uint32_t now = millis();


  if (WiFi.status() == WL_CONNECTED) {
    if (!wifiWasConnected) {
      wifiWasConnected = true;
      Serial.printf("[WIFI] CONNECTED IP=%s CHANNEL=%d STA MAC=%s\n",
        WiFi.localIP().toString().c_str(), WiFi.channel(), WiFi.macAddress().c_str());
      startESPNow();
    }
    if (!espNowReady && now - tEspRetry >= ESPNOW_RETRY_MS) {
      tEspRetry = now;
      startESPNow();
    }
  } else {
    if (wifiWasConnected) {
      wifiWasConnected = false;
      if (espNowInitialized) esp_now_deinit();
      espNowInitialized = espNowReady = gatewayPeerAdded = false;
      txBusy = false;
      Serial.println("[WIFI] DISCONNECTED; menunggu reconnect");
    }
    if (now - tWifiRetry >= WIFI_RETRY_MS) {
      tWifiRetry = now;
      WiFi.reconnect();
    }
  }




  if (now - tRead >= READ_MS) {
    tRead = now;
    for (uint8_t i = 0; i < N; ++i) processFinger(i);
    histIndex = (histIndex + 1) % MEDIAN_N;
  }


  if (now - tSend >= SEND_MS) {
    tSend = now;
    sendFlexPacket();
  }


  printData();
}



