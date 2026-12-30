
/*
 * BISCO VR3 TRAINING & TEST SYSTEM
 * ESP32 GATEWAY
 *
 * Serial Monitor : 115200
 * VR3 UART       : 9600
 * RX             : GPIO16
 * TX             : GPIO17
 */

#include <Arduino.h>
#include "VoiceRecognitionV3.h"

// ============================================
// KONFIGURASI VR3
// ============================================

constexpr int VR_RX = 16;
constexpr int VR_TX = 17;

VR myVR(VR_RX, VR_TX);

uint8_t buf[255];

bool testEnabled = false;
int activeBank = -1;

String serialInput = "";

// ============================================
// DAFTAR RECORD
// ============================================

uint8_t biscoRecords[] = {
  0, 1, 2, 3, 4, 5,
  6, 7, 8, 9, 10, 11,
  12, 13, 14, 15, 16
};

const char* voiceNames[] = {
  "GENGGAM",       // 0
  "LEPAS",         // 1
  "KANAN",         // 2
  "KIRI",          // 3
  "KEDUANYA",      // 4
  "BANK SATU",     // 5
  "SATU",          // 6
  "DUA",           // 7
  "TIGA",          // 8
  "EMPAT",         // 9
  "LIMA",          // 10
  "BANK DUA",      // 11
  "ENAM",          // 12
  "TUJUH",         // 13
  "DELAPAN",       // 14
  "SEMBILAN",      // 15
  "SEPULUH"        // 16
};

// ============================================
// KONFIGURASI BANK
// ============================================

// BANK 0: SELECTOR
const uint8_t BANK_0[] = {
  0, 1, 2, 3, 4, 5, 11
};

// BANK 1: ANGKA 1-5
const uint8_t BANK_1[] = {
  0, 1, 6, 7, 8, 9, 10
};

// BANK 2: ANGKA 6-10
const uint8_t BANK_2[] = {
  0, 1, 12, 13, 14, 15, 16
};

// ============================================
// VALIDASI
// ============================================

bool validRecord(int record) {
  return record >= 0 && record <= 16;
}

bool isNumber(String value) {
  if (value.length() == 0) return false;

  for (unsigned int i = 0; i < value.length(); i++) {
    if (!isDigit(value[i])) return false;
  }

  return true;
}

// ============================================
// MENU
// ============================================

void printHelp() {
  Serial.println();
  Serial.println("========================================");
  Serial.println("       BISCO VR3 TRAINING SYSTEM");
  Serial.println("========================================");
  Serial.println("help                 : Tampilkan menu");
  Serial.println("list                 : Daftar record");
  Serial.println("sigtrain 0 GENGGAM   : Training signature");
  Serial.println("record               : Cek semua record");
  Serial.println("record 0             : Cek satu record");
  Serial.println("bank 0               : Load BANK SELECTOR");
  Serial.println("bank 1               : Load BANK ANGKA 1-5");
  Serial.println("bank 2               : Load BANK ANGKA 6-10");
  Serial.println("load 0 1 2           : Load record manual");
  Serial.println("clear                : Kosongkan recognizer");
  Serial.println("vr                   : Cek record aktif");
  Serial.println("test                 : Mulai pengujian");
  Serial.println("stop                 : Hentikan pengujian");
  Serial.println("========================================");
  Serial.println();
}

void printRecords() {
  Serial.println();
  Serial.println("===== DAFTAR RECORD BISCO =====");

  for (int i = 0; i <= 16; i++) {
    Serial.printf(
      "Record %02d : %s\n",
      i,
      voiceNames[i]
    );
  }

  Serial.println("===============================");
}

// ============================================
// TRAINING VOICE
// ============================================

void trainVoice(int record, String signature) {
  testEnabled = false;

  if (!validRecord(record)) {
    Serial.println("[ERROR] Record tidak valid");
    return;
  }

  signature.trim();

  if (signature.length() > 10) {
    Serial.println("[ERROR] Signature maksimal 10 karakter");
    return;
  }

  memset(buf, 0, sizeof(buf));

  Serial.println();
  Serial.println("========================================");

  Serial.printf("TRAIN RECORD : %d\n", record);
  Serial.printf("UCAPKAN      : %s\n", voiceNames[record]);
  Serial.printf("SIGNATURE    : %s\n", signature.c_str());

  Serial.println("Ikuti indikator LED atau prompt VR3.");
  Serial.println("Ucapkan kata yang sama saat diminta ulang.");
  Serial.println("========================================");

  int result;

  if (signature.length() == 0) {
    result = myVR.train(
      (uint8_t)record,
      buf
    );
  } else {
    result = myVR.trainWithSignature(
      (uint8_t)record,
      signature.c_str(),
      signature.length(),
      buf
    );
  }

  if (result >= 3 &&
      buf[0] > 0 &&
      buf[1] == record &&
      (buf[2] == 0x00 || buf[2] == 0xF0)) {

    Serial.println();
    Serial.println("[SUCCESS] TRAINING BERHASIL");

    Serial.printf(
      "Record %d : %s\n",
      record,
      voiceNames[record]
    );

    if (buf[2] == 0xF0) {
      Serial.println("[WARNING] Signature terpotong");
    }

  } else {
    Serial.printf(
      "[FAILED] Result:%d Status:0x%02X\n",
      result,
      buf[2]
    );

    Serial.println("Silakan ulangi training.");
  }

  Serial.println();
}

// ============================================
// CEK STATUS RECORD
// ============================================

void checkVoiceRecord(uint8_t record) {
  memset(buf, 0, sizeof(buf));

  int result = myVR.checkRecord(
    buf,
    &record,
    1
  );

  if (result < 0 ||
      buf[0] != 1 ||
      buf[1] != record) {

    Serial.printf(
      "Record %02u : CHECK FAILED\n",
      record
    );

    return;
  }

  Serial.printf(
    "Record %02u : %-12s : %s\n",
    record,
    voiceNames[record],
    buf[2] == 0x01 ? "TRAINED" :
    buf[2] == 0x00 ? "UNTRAINED" : "UNKNOWN"
  );
}

void checkAllRecords() {
  testEnabled = false;

  Serial.println();
  Serial.println("===== STATUS RECORD BISCO =====");

  for (unsigned int i = 0;
       i < sizeof(biscoRecords);
       i++) {

    checkVoiceRecord(biscoRecords[i]);
    delay(50);
  }

  Serial.println("===============================");
}

// ============================================
// CLEAR RECOGNIZER
// ============================================

bool clearRecognizer() {
  testEnabled = false;

  int result = myVR.clear();

  if (result == 0) {
    activeBank = -1;
    Serial.println("[CLEAR] Recognizer dikosongkan");
    return true;
  }

  Serial.printf("[CLEAR] FAILED: %d\n", result);
  return false;
}

// ============================================
// LOAD RECORD
// ============================================

bool loadRecords(uint8_t* records, uint8_t count) {
  memset(buf, 0, sizeof(buf));

  int result = myVR.load(
    records,
    count,
    buf
  );

  if (result < 1) {
    Serial.println("[LOAD] FAILED");
    return false;
  }

  Serial.println();
  Serial.println("===== LOAD RECORD =====");

  uint8_t processed = 0;
  bool success = true;

  for (int i = 1; i + 1 < result; i += 2) {
    uint8_t record = buf[i];
    uint8_t status = buf[i + 1];

    Serial.printf("Record %u : ", record);

    switch (status) {
      case 0x00:
        Serial.println("LOADED");
        processed++;
        break;

      case 0xFC:
        Serial.println("ALREADY LOADED");
        processed++;
        break;

      case 0xFD:
        Serial.println("RECOGNIZER FULL");
        success = false;
        break;

      case 0xFE:
        Serial.println("UNTRAINED");
        success = false;
        break;

      default:
        Serial.printf("ERROR 0x%02X\n", status);
        success = false;
        break;
    }
  }

  Serial.println("=======================");

  if (processed != count) {
    success = false;
  }

  return success;
}

// ============================================
// LOAD BANK BISCO
// ============================================

bool loadBank(uint8_t bank) {
  if (bank > 2) {
    Serial.println("[ERROR] Bank harus 0, 1, atau 2");
    return false;
  }

  // Simpan status pengujian sebelum bank diganti
  bool resumeTest = testEnabled;

  // Kosongkan recognizer
  if (!clearRecognizer()) {
    return false;
  }

  delay(100);

  uint8_t count = 0;
  bool success = false;

  Serial.println();
  Serial.printf("[INFO] Memuat BANK %u\n", bank);

  switch (bank) {
    case 0:
      count = sizeof(BANK_0) / sizeof(BANK_0[0]);
      success = loadRecords(
        (uint8_t*)BANK_0,
        count
      );
      break;

    case 1:
      count = sizeof(BANK_1) / sizeof(BANK_1[0]);
      success = loadRecords(
        (uint8_t*)BANK_1,
        count
      );
      break;

    case 2:
      count = sizeof(BANK_2) / sizeof(BANK_2[0]);
      success = loadRecords(
        (uint8_t*)BANK_2,
        count
      );
      break;
  }

  if (success) {
    activeBank = bank;
    testEnabled = resumeTest;

    Serial.printf(
      "[OK] BANK %u berhasil dimuat\n",
      bank
    );

    if (testEnabled) {
      Serial.println("[INFO] Recognition dilanjutkan");
    }

    return true;
  }

  activeBank = -1;
  testEnabled = false;

  Serial.println("[ERROR] Gagal memuat bank");
  return false;
}

// ============================================
// CEK RECOGNIZER
// ============================================

void checkRecognizer() {
  memset(buf, 0, sizeof(buf));

  int result = myVR.checkRecognizer(buf);

  if (result < 8) {
    Serial.println("[VR] CHECK FAILED");
    return;
  }

  Serial.println();
  Serial.println("===== RECORD AKTIF =====");

  for (int i = 0; i < 7; i++) {
    uint8_t record = buf[i + 1];

    Serial.printf("Slot %d : ", i);

    if (record == 0xFF) {
      Serial.println("EMPTY");

    } else if (validRecord(record)) {
      Serial.printf(
        "%u - %s\n",
        record,
        voiceNames[record]
      );

    } else {
      Serial.println(record);
    }
  }

  Serial.println("========================");
}

// ============================================
// SERIAL COMMAND PROCESSING
// ============================================

void processCommand(String command) {
  command.trim();

  if (command.length() == 0) return;

  int separator = command.indexOf(' ');

  String action = separator < 0
    ? command
    : command.substring(0, separator);

  String args = separator < 0
    ? ""
    : command.substring(separator + 1);

  action.toLowerCase();
  args.trim();

  // HELP
  if (action == "help") {
    printHelp();
  }

  // LIST
  else if (action == "list") {
    printRecords();
  }

  // TRAIN
  else if (action == "train") {
    if (!isNumber(args)) {
      Serial.println("Format: train 0");
      return;
    }

    trainVoice(args.toInt(), "");
  }

  // SIGNATURE TRAIN
  else if (action == "sigtrain") {
    int pos = args.indexOf(' ');

    if (pos < 0) {
      Serial.println("Format: sigtrain 0 GENGGAM");
      return;
    }

    String id = args.substring(0, pos);
    String signature = args.substring(pos + 1);

    signature.trim();

    if (!isNumber(id) || signature.length() == 0) {
      Serial.println("[ERROR] Format tidak valid");
      return;
    }

    trainVoice(id.toInt(), signature);
  }

  // CEK RECORD
  else if (action == "record") {
    if (args.length() == 0) {
      checkAllRecords();

    } else if (isNumber(args) &&
               validRecord(args.toInt())) {

      testEnabled = false;
      checkVoiceRecord(args.toInt());

    } else {
      Serial.println("[ERROR] Record tidak valid");
    }
  }

  // LOAD BANK
  else if (action == "bank") {
    if (!isNumber(args)) {
      Serial.println("Format: bank 0 / bank 1 / bank 2");
      return;
    }

    loadBank(args.toInt());
  }

  // LOAD RECORD MANUAL
  else if (action == "load") {
    uint8_t records[7];
    uint8_t count = 0;

    while (args.length() > 0) {
      if (count >= 7) {
        Serial.println("[ERROR] Maksimal 7 record");
        return;
      }

      int pos = args.indexOf(' ');

      String token = pos < 0
        ? args
        : args.substring(0, pos);

      if (!isNumber(token) ||
          !validRecord(token.toInt())) {

        Serial.println("[ERROR] Record tidak valid");
        return;
      }

      records[count++] = token.toInt();

      if (pos < 0) break;

      args = args.substring(pos + 1);
      args.trim();
    }

    if (count > 0) {
      testEnabled = false;
      loadRecords(records, count);
    }
  }

  // CLEAR
  else if (action == "clear") {
    clearRecognizer();
  }

  // CHECK ACTIVE RECORD
  else if (action == "vr") {
    checkRecognizer();
  }

  // START TEST
  else if (action == "test") {
    if (activeBank < 0) {
      Serial.println("[ERROR] Muat bank terlebih dahulu");
      return;
    }

    testEnabled = true;
    Serial.println("[TEST] Silakan ucapkan command");
  }

  // STOP TEST
  else if (action == "stop") {
    testEnabled = false;
    Serial.println("[TEST] STOP");
  }

  else {
    Serial.println("[ERROR] Command tidak dikenal");
    Serial.println("Ketik help untuk melihat menu");
  }
}

// ============================================
// TEST PENGENALAN SUARA
// ============================================

void serviceRecognition() {
  if (!testEnabled) return;

  int result = myVR.recognize(buf, 50);

  if (result >= 4) {
    uint8_t record = buf[1];

    Serial.println();
    Serial.println("===== VOICE DETECTED =====");

    Serial.printf("Record : %u\n", record);

    if (validRecord(record)) {
      Serial.printf(
        "Command: %s\n",
        voiceNames[record]
      );
    }

    Serial.print("Signature: ");

    for (int i = 0;
         i < buf[3] && i + 4 < result;
         i++) {

      Serial.write(buf[i + 4]);
    }

    Serial.println();
    Serial.println("==========================");

    // BANK SATU: pindah dari BANK 0 ke BANK 1
    if (activeBank == 0 && record == 5) {
      Serial.println("[BANK] Perintah BANK SATU terdeteksi");
      loadBank(1);
    }

    // BANK DUA: pindah dari BANK 0 ke BANK 2
    else if (activeBank == 0 && record == 11) {
      Serial.println("[BANK] Perintah BANK DUA terdeteksi");
      loadBank(2);
    }
  }
}

// ============================================
// SETUP
// ============================================

void setup() {
  Serial.begin(115200);

  Serial2.begin(
    9600,
    SERIAL_8N1,
    VR_RX,
    VR_TX
  );

  myVR.begin(9600);

  delay(500);

  Serial.println();
  Serial.println("BISCO VR3 TRAINING SYSTEM");
  Serial.println("ESP32 UART2 GPIO16 / GPIO17");
  Serial.println("VR3 Baud Rate: 9600");

  if (myVR.clear() == 0) {
    Serial.println("[VR3] MODULE READY");
  } else {
    Serial.println("[VR3] MODULE NOT DETECTED");
    Serial.println("Periksa wiring dan library");
  }

  printHelp();
  printRecords();
}

// ============================================
// LOOP
// ============================================

void loop() {
  while (Serial.available()) {
    char c = Serial.read();

    if (c == '\n' || c == '\r') {
      if (serialInput.length() > 0) {
        processCommand(serialInput);
        serialInput = "";
      }

    } else {
      if (serialInput.length() < 100) {
        serialInput += c;
      } else {
        serialInput = "";
        Serial.println("[ERROR] Input terlalu panjang");
      }
    }
  }

  serviceRecognition();
}
