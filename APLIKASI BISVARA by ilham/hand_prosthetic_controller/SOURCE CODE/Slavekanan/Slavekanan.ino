/*
 * BISCO THREE INPUT V1 — ESP32 #2 SLAVE KANAN
 * Gabungan Waveshare Kanan v2 + Slave Flex V06
 * Arduino-ESP32 Core 3.x, SCServo SC09, ESP-NOW Unified Packet V3
 * Wi-Fi: baemaxx / maxvers1 (2.4 GHz)
 */
#define DEVICE_IS_LEFT 0
#include <Arduino.h>
#include <WiFi.h>
#include <esp_now.h>
#include <esp_wifi.h>
#include <ArduinoOTA.h>
#include <SCServo.h>
#include <math.h>
#include <string.h>

static const char *WIFI_SSID = "baemaxx";
static const char *WIFI_PASSWORD = "maxvers1";
static const char *OTA_HOSTNAME = "BISCO-Slave-Kanan";
static const char *OTA_PASSWORD = "123"; // Ganti sebelum pemakaian di luar lab.

constexpr int SERVO_RX = 18;
constexpr int SERVO_TX = 19;
constexpr int SERVO_BAUD = 1000000;
constexpr uint8_t N_SERVOS = 5;
#if DEVICE_IS_LEFT
const uint8_t servoIDs[N_SERVOS] = {6, 7, 8, 9, 10};
const char *HAND_NAME = "KIRI";
#else
const uint8_t servoIDs[N_SERVOS] = {1, 2, 3, 4, 5};
const char *HAND_NAME = "KANAN";
#endif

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

SCSCL sc;
constexpr uint16_t MOVE_TIME_MS = 500;
constexpr uint16_t SERVO_SPEED = 1500;
constexpr uint32_t RELEASE_WAIT_MS = 850;
constexpr uint32_t DATA_TIMEOUT_MS = 800;
constexpr uint32_t FLEX_OUTPUT_TIMEOUT_MS = 500;
constexpr uint32_t WIFI_RETRY_MS = 5000;
constexpr uint32_t SERVO_TICK_MS = 20;
constexpr int MIN_ANGLE = 10;
constexpr int MAX_ANGLE = 170;
constexpr int MAX_STEP_DEG = 4;
const int TARGET_DEADBAND[N_SERVOS] = {3, 4, 3, 3, 4};
const uint16_t RELEASE_ANGLES[N_SERVOS] = {10, 10, 10, 10, 10};
const uint16_t HOLD_ANGLES[N_SERVOS] = {150, 160, 160, 165, 170};

#if DEVICE_IS_LEFT
const uint16_t NUMBER_1_5[5][N_SERVOS] = {
  {150, 10, 160, 165, 170},
  {145, 10, 10, 165, 170},
  {140, 10, 10, 10, 165},
  {145, 10, 10, 10, 10},
  {10, 10, 10, 10, 10}
};
const uint16_t NUMBER_6_10[5][N_SERVOS] = {
  {140, 10, 10, 10, 165},
  {145, 10, 10, 10, 10},
  {145, 10, 10, 10, 10},
  {145, 10, 10, 10, 10},
  {10, 10, 10, 10, 10}
};
#else
const uint16_t NUMBER_1_5[5][N_SERVOS] = {
  {150, 10, 160, 165, 170},
  {145, 10, 10, 165, 170},
  {140, 10, 10, 10, 165},
  {145, 10, 10, 10, 10},
  {10, 10, 10, 10, 10}
};
const uint16_t NUMBER_6_10[5][N_SERVOS] = {
  {140, 10, 10, 10, 165},
  {140, 10, 10, 10, 165},
  {145, 10, 10, 10, 10},
  {10, 10, 10, 10, 10},
  {10, 10, 10, 10, 10}
};
#endif

// RX queue agar callback Wi-Fi tidak mengakses servo.
constexpr uint8_t RX_QUEUE_SIZE = 12;
BiscoPacketV3 rxQueue[RX_QUEUE_SIZE];
uint8_t rxHead = 0, rxTail = 0;
portMUX_TYPE rxMux = portMUX_INITIALIZER_UNLOCKED;
volatile uint32_t rxValid = 0;
volatile uint32_t rxRejected = 0;
volatile uint32_t rxDropped = 0;
const uint8_t MAC_GATEWAY[6] = {0x94, 0x54, 0xC5, 0xAF, 0x16, 0x34};
uint8_t gatewayMac[6] = {};
bool gatewayLocked = false;
bool haveSequence = false;
uint32_t lastSequence = 0;
uint32_t lastGatewayPacketMs = 0;

uint8_t activeMode = 255;
bool torqueEnabled = false;
bool standbyPending = false;
uint32_t standbyStartMs = 0;
bool otaStarted = false;
bool espNowReady = false;
bool espNowInitialized = false;
bool wifiWasConnected = false;
uint32_t wifiRetryMs = 0;
uint32_t servoTickMs = 0;
uint32_t statusMs = 0;
bool timeoutPrinted = false;
bool flexAuthorized = false;
bool flexFault = false;
uint32_t lastFlexOutputMs = 0;
uint32_t flexRx = 0;
uint8_t torqueCount = 0;

bool servoDetected[N_SERVOS] = {};
int targetAngle[N_SERVOS] = {10, 10, 10, 10, 10};
int commandAngle[N_SERVOS] = {10, 10, 10, 10, 10};

int angleToPosition(int angle) {
  angle = constrain(angle, 0, 300);
  return (int)lroundf((float)angle * 1023.0f / 300.0f);
}

void setTorque(bool enable) {
  if (torqueEnabled == enable) return;
  torqueCount = 0;
  for (uint8_t i = 0; i < N_SERVOS; ++i) {
    if (!servoDetected[i]) continue;
    int result = sc.EnableTorque(servoIDs[i], enable ? 1 : 0);
    if (result < 0) Serial.printf("[SERVO] ID %u torque error=%d\n", servoIDs[i], result);
    else if (enable) ++torqueCount;
  }
  // Flag indicates requested torque; count reflects successful library calls,
  // not physical verification of torque or angle.
  torqueEnabled = enable;
  Serial.printf("[TORQUE-%s] %s\n", HAND_NAME, enable ? "ON" : "OFF");
}

void scanServos() {
  uint8_t found = 0;
  Serial.printf("\n[SCAN] SC09 %s\n", HAND_NAME);
  for (uint8_t i = 0; i < N_SERVOS; ++i) {
    int result = sc.Ping(servoIDs[i]);
    servoDetected[i] = (result == servoIDs[i]);
    if (servoDetected[i]) ++found;
    Serial.printf("J%u | ID:%u | %s | PING:%d\n", i + 1, servoIDs[i],
      servoDetected[i] ? "DETECTED" : "NOT DETECTED", result);
    delay(35);
  }
  Serial.printf("[SCAN] %u/5 servo terdeteksi\n", found);
}

void setTargets(const uint16_t (&angles)[N_SERVOS]) {
  for (uint8_t i = 0; i < N_SERVOS; ++i) targetAngle[i] = constrain((int)angles[i], MIN_ANGLE, MAX_ANGLE);
}

void moveImmediate(const uint16_t (&angles)[N_SERVOS]) {
  uint16_t positions[N_SERVOS], times[N_SERVOS], speeds[N_SERVOS];
  for (uint8_t i = 0; i < N_SERVOS; ++i) {
    int a = constrain((int)angles[i], MIN_ANGLE, MAX_ANGLE);
    targetAngle[i] = commandAngle[i] = a;
    positions[i] = angleToPosition(a);
    times[i] = MOVE_TIME_MS;
    speeds[i] = SERVO_SPEED;
  }
  sc.SyncWritePos((uint8_t *)servoIDs, N_SERVOS, positions, times, speeds);
  Serial.printf("[%s] target %u,%u,%u,%u,%u\n", HAND_NAME,
    angles[0], angles[1], angles[2], angles[3], angles[4]);
}

void moveReleaseImmediate() { moveImmediate(RELEASE_ANGLES); }
void moveHoldTarget() { setTargets(HOLD_ANGLES); }

void beginStandby() {
  if (activeMode == MODE_STANDBY) return;
  activeMode = MODE_STANDBY;
  standbyPending = true;
  setTorque(true);
  moveReleaseImmediate();
  standbyStartMs = millis();
  Serial.printf("[MODE-%s] STANDBY: RELEASE -> %lu ms -> TORQUE OFF\n", HAND_NAME, (unsigned long)RELEASE_WAIT_MS);
}

void setMode(uint8_t mode) {
  if (mode > MODE_FLEX) return;
  if (mode == MODE_STANDBY) { beginStandby(); return; }
  if (activeMode == mode) return;
  activeMode = mode;
  standbyPending = false;
  setTorque(true);
  moveReleaseImmediate();
  Serial.printf("[MODE-%s] %s AKTIF\n", HAND_NAME,
    mode == MODE_VR3 ? "VR3" : mode == MODE_APP ? "APP" : "FLEX");
}

void serviceStandby() {
  if (!standbyPending) return;
  if ((uint32_t)(millis() - standbyStartMs) >= RELEASE_WAIT_MS) {
    standbyPending = false;
    if (activeMode == MODE_STANDBY) setTorque(false);
  }
}

void processPose(int16_t pose) {
  if (activeMode == MODE_STANDBY || activeMode > MODE_FLEX) return;
  if (pose == -1) { setTargets(RELEASE_ANGLES); return; }
  if (pose == 0) { moveHoldTarget(); return; }
  if (pose >= 6 && pose <= 10) { setTargets(NUMBER_6_10[pose - 6]); return; }
#if DEVICE_IS_LEFT
  if (pose >= 11 && pose <= 15) { setTargets(NUMBER_1_5[pose - 11]); return; }
  if (pose >= 1 && pose <= 5) return;
#else
  if (pose >= 1 && pose <= 5) { setTargets(NUMBER_1_5[pose - 1]); return; }
  if (pose >= 11 && pose <= 15) return;
#endif
  Serial.printf("[POSE-%s] pose %d tidak tersedia\n", HAND_NAME, (int)pose);
}

void processFlexOutput(const BiscoPacketV3 &p) {
  int incoming[N_SERVOS];
  for (uint8_t i = 0; i < N_SERVOS; ++i) {
    incoming[i] = p.angles[i];
    if (incoming[i] != 10 && incoming[i] != 160) {
      rxRejected++;
      return;
    }
  }
  if (!flexAuthorized || flexFault) return;
  if (activeMode != MODE_FLEX) setMode(MODE_FLEX);
  for (uint8_t i = 0; i < N_SERVOS; ++i) {
    if (abs(incoming[i] - targetAngle[i]) >= TARGET_DEADBAND[i]) targetAngle[i] = incoming[i];
  }
  lastFlexOutputMs = millis();
  ++flexRx;
}

void serviceServoRamp() {
  uint32_t now = millis();
  if ((uint32_t)(now - servoTickMs) < SERVO_TICK_MS) return;
  servoTickMs = now;
  if (activeMode == MODE_STANDBY || !torqueEnabled) return;

  uint16_t positions[N_SERVOS], times[N_SERVOS], speeds[N_SERVOS];
  bool changed = false;
  for (uint8_t i = 0; i < N_SERVOS; ++i) {
    int diff = targetAngle[i] - commandAngle[i];
    if (diff == 0) {
      positions[i] = angleToPosition(commandAngle[i]);
      times[i] = 0;
      speeds[i] = activeMode == MODE_FLEX ? 1000 : SERVO_SPEED;
      continue;
    }
    int step = constrain(diff, -MAX_STEP_DEG, MAX_STEP_DEG);
    commandAngle[i] += step;
    positions[i] = angleToPosition(commandAngle[i]);
    times[i] = 0;
    speeds[i] = activeMode == MODE_FLEX ? 1000 : SERVO_SPEED;
    changed = true;
  }
  if (changed) sc.SyncWritePos((uint8_t *)servoIDs, N_SERVOS, positions, times, speeds);
}

bool dequeuePacket(BiscoPacketV3 &packet) {
  bool found = false;
  portENTER_CRITICAL(&rxMux);
  if (rxTail != rxHead) {
    packet = rxQueue[rxTail];
    rxTail = (rxTail + 1) % RX_QUEUE_SIZE;
    found = true;
  }
  portEXIT_CRITICAL(&rxMux);
  return found;
}

void onEspNowReceive(const esp_now_recv_info_t *info, const uint8_t *data, int len) {
  if (!info || !info->src_addr || !data || len != (int)sizeof(BiscoPacketV3)) {
    rxRejected++;
    return;
  }
  BiscoPacketV3 p;
  memcpy(&p, data, sizeof(p));
  if (memcmp(info->src_addr, MAC_GATEWAY, 6) != 0 ||
      p.magic != BISCO_MAGIC || p.version != BISCO_VERSION) { rxRejected++; return; }
  if (p.type == PKT_BEACON || p.type == PKT_FLEX_REPORT) return;
  if (p.mode > MODE_FLEX || (p.type != PKT_MODE && p.type != PKT_HEARTBEAT &&
      p.type != PKT_POSE && p.type != PKT_FLEX_OUTPUT)) { ++rxRejected; return; }
  if (p.type == PKT_FLEX_OUTPUT) {
    if (p.mode != MODE_FLEX || p.hand != (DEVICE_IS_LEFT ? HAND_LEFT : HAND_RIGHT)) {
      ++rxRejected; return;
    }
    for (uint8_t i = 0; i < N_SERVOS; ++i) {
      if (p.angles[i] != 10 && p.angles[i] != 160) { ++rxRejected; return; }
    }
  }

  portENTER_CRITICAL(&rxMux);
  if (!gatewayLocked) {
    if (p.type != PKT_MODE && p.type != PKT_HEARTBEAT) {
      portEXIT_CRITICAL(&rxMux);
      rxRejected++;
      return;
    }
    memcpy(gatewayMac, info->src_addr, 6);
    gatewayLocked = true;
  } else if (memcmp(gatewayMac, info->src_addr, 6) != 0) {
    portEXIT_CRITICAL(&rxMux);
    rxRejected++;
    return;
  }
  if (haveSequence &&
      (uint32_t)(millis() - lastGatewayPacketMs) > DATA_TIMEOUT_MS) {
    haveSequence = false; // izinkan sequence reset setelah Gateway reboot
  }
  if (haveSequence && (int32_t)(p.sequence - lastSequence) <= 0) {
    portEXIT_CRITICAL(&rxMux);
    rxRejected++;
    return;
  }
  lastSequence = p.sequence;
  haveSequence = true;
  lastGatewayPacketMs = millis();
  uint8_t next = (rxHead + 1) % RX_QUEUE_SIZE;
  if (next == rxTail) rxDropped++;
  else { rxQueue[rxHead] = p; rxHead = next; }
  rxValid++;
  portEXIT_CRITICAL(&rxMux);
}

void startESPNow() {
  if (espNowReady || WiFi.status() != WL_CONNECTED) return;
  if (esp_now_init() != ESP_OK) {
    Serial.println("[ESP-NOW] init gagal");
    return;
  }
  esp_now_register_recv_cb(onEspNowReceive);
  espNowInitialized = espNowReady = true;
  Serial.printf("[ESP-NOW] Slave %s receiver Unified V3 siap\n", HAND_NAME);
}

void servicePackets() {
  BiscoPacketV3 p;
  while (dequeuePacket(p)) {
    if (p.type == PKT_MODE || p.type == PKT_HEARTBEAT) {
      if (p.mode == MODE_FLEX) {
        if (!flexFault && !flexAuthorized) {
          flexAuthorized = true;
          if (activeMode != MODE_FLEX) beginStandby();
          Serial.printf("[FLEX-%s] menunggu target valid\n", HAND_NAME);
        }
        // Heartbeat saja tidak menyalakan torque FLEX.
      } else {
        flexAuthorized = false;
        flexFault = false;
        setMode(p.mode);
      }
    } else if (p.type == PKT_POSE) {
      if ((activeMode == MODE_VR3 || activeMode == MODE_APP) && p.mode == activeMode) {
#if DEVICE_IS_LEFT
        if (p.hand == HAND_LEFT || p.hand == HAND_BOTH) processPose(p.pose);
#else
        if (p.hand == HAND_RIGHT || p.hand == HAND_BOTH) processPose(p.pose);
#endif
      }
    } else if (p.type == PKT_FLEX_OUTPUT) {
      if (flexAuthorized && !flexFault && p.mode == MODE_FLEX) {
#if DEVICE_IS_LEFT
        if (p.hand == HAND_LEFT) processFlexOutput(p);
#else
        if (p.hand == HAND_RIGHT) processFlexOutput(p);
#endif
      }
    }
  }
}

void serviceWiFiAndOTA() {
  if (WiFi.status() == WL_CONNECTED) {
    if (!wifiWasConnected) {
      wifiWasConnected = true;
      Serial.printf("[WIFI] CONNECTED IP=%s CH=%d STA MAC=%s\n",
        WiFi.localIP().toString().c_str(), WiFi.channel(), WiFi.macAddress().c_str());
      startESPNow();
    }
    if (!espNowReady && (uint32_t)(millis() - wifiRetryMs) >= 1000) {
      wifiRetryMs = millis();
      startESPNow();
    }
    if (!otaStarted) {
      ArduinoOTA.setHostname(OTA_HOSTNAME);
      ArduinoOTA.setPassword(OTA_PASSWORD);
      ArduinoOTA.begin();
      otaStarted = true;
      Serial.printf("[OTA] %s ready | IP %s\n", OTA_HOSTNAME, WiFi.localIP().toString().c_str());
    }
    ArduinoOTA.handle();
  } else {
    if (wifiWasConnected) {
      wifiWasConnected = false;
      if (espNowInitialized) esp_now_deinit();
      espNowInitialized = espNowReady = false;
      otaStarted = false;
      if (activeMode == MODE_FLEX || flexAuthorized) flexFault = true;
      flexAuthorized = false;
      beginStandby();
      portENTER_CRITICAL(&rxMux);
      rxHead = rxTail = 0;
      gatewayLocked = haveSequence = false;
      portEXIT_CRITICAL(&rxMux);
      Serial.println("[WIFI] lost; STANDBY; menunggu reconnect");
    }
    if ((uint32_t)(millis() - wifiRetryMs) >= WIFI_RETRY_MS) {
      wifiRetryMs = millis();
      WiFi.reconnect();
    }
  }
}

void printStatus() {
  uint32_t now = millis();
  if (now - statusMs < 1000) return;
  statusMs = now;
  Serial.printf("[STATUS-%s] MODE:%u WIFI:%s CH:%d ESPNOW:%s RX:%lu REJECT:%lu DROP:%lu TORQUE:%s\n",
    HAND_NAME, activeMode, WiFi.status() == WL_CONNECTED ? "ON" : "OFF", WiFi.channel(),
    espNowReady ? "READY" : "WAIT", (unsigned long)rxValid,
    (unsigned long)rxRejected, (unsigned long)rxDropped, torqueEnabled ? "ON" : "OFF");
  Serial.printf("FLEX_RX:%lu FLEX_FAULT:%s TORQUE_CMD_OK:%u/5 TARGET:%d,%d,%d,%d,%d CMD:%d,%d,%d,%d,%d\n",
    (unsigned long)flexRx, flexFault ? "YES" : "NO", torqueCount,
    targetAngle[0], targetAngle[1], targetAngle[2], targetAngle[3], targetAngle[4],
    commandAngle[0], commandAngle[1], commandAngle[2], commandAngle[3], commandAngle[4]);
}

void setup() {
  Serial.begin(115200);
  delay(200);
  Serial.printf("\n=== BISCO THREE INPUT V1 | SLAVE %s ===\n", HAND_NAME);
  Serial1.begin(SERVO_BAUD, SERIAL_8N1, SERVO_RX, SERVO_TX);
  sc.pSerial = &Serial1;
  scanServos();
  beginStandby(); // boot lokal: RELEASE -> torque OFF

  WiFi.mode(WIFI_STA);
  WiFi.setSleep(false);
  WiFi.setAutoReconnect(true);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.printf("[WIFI] SSID=%s | STA MAC=%s\n", WIFI_SSID, WiFi.macAddress().c_str());
  Serial.println("[SERVO] UART1 GPIO18/19 @1Mbps | deadband 3,4,3,3,4 | slew 4deg/20ms");
}

void loop() {
  serviceStandby();
  serviceWiFiAndOTA();
  servicePackets();

  bool gatewayTimedOut;
  portENTER_CRITICAL(&rxMux);
  gatewayTimedOut = gatewayLocked &&
    (uint32_t)(millis() - lastGatewayPacketMs) > DATA_TIMEOUT_MS;
  portEXIT_CRITICAL(&rxMux);
  uint32_t now = millis();
  bool flexTimedOut = activeMode == MODE_FLEX &&
    (uint32_t)(now - lastFlexOutputMs) > FLEX_OUTPUT_TIMEOUT_MS;
  if ((gatewayTimedOut && activeMode != MODE_STANDBY) || flexTimedOut) {
    if (activeMode == MODE_FLEX || flexAuthorized) {
      flexFault = true;
      flexAuthorized = false;
    }
    if (!timeoutPrinted) {
      Serial.printf("[FAILSAFE-%s] %s timeout -> RELEASE + TORQUE OFF\n", HAND_NAME,
        flexTimedOut ? "FLEX_OUTPUT" : "Gateway");
      timeoutPrinted = true;
    }
    beginStandby();
  } else if (!gatewayTimedOut && !flexTimedOut) {
    timeoutPrinted = false;
  }

  serviceServoRamp();
  printStatus();
}
