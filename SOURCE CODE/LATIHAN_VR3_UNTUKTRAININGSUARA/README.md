

# BISCO VR3 TRAINING & TESTING SYSTEM

**Voice Recognition Module V3 — ESP32 Gateway**

Repository ini berisi program untuk melakukan konfigurasi, pelatihan (*training*), penyimpanan, pemuatan (*loading*), dan pengujian pengenalan suara menggunakan **Voice Recognition Module V3 (VR3)** yang terhubung dengan ESP32 melalui komunikasi UART.

Program ini dikembangkan sebagai tahap awal pengembangan sistem kendali suara pada **BISCO Prosthetic Hand**, sebelum diintegrasikan dengan sistem komunikasi ESP-NOW dan aktuator prostetik bilateral.

---

## 1. System Architecture

Sistem menggunakan ESP32 sebagai pengendali utama yang berkomunikasi dengan modul VR3 melalui UART2.

```text
                  USER VOICE INPUT
                         |
                         v
              +----------------------+
              | Voice Recognition V3 |
              |       (VR3)          |
              +----------------------+
                         |
                    UART 9600
                         |
                         v
              +----------------------+
              |      ESP32           |
              |   Gateway Controller |
              +----------------------+
                         |
          +--------------+--------------+
          |              |              |
          v              v              v
      TRAINING        BANK SYSTEM    RECOGNITION
          |              |              |
          v              v              v
      sigtrain       Load Bank      Voice Record
      train          Bank 0-2       Detection
          |              |              |
          +--------------+--------------+
                         |
                         v
                 SERIAL MONITOR
                  115200 BAUD
```

### Komponen Sistem

| Komponen | Fungsi |
|---|---|
| ESP32 | Pengendali utama dan pemroses perintah |
| VR3 | Modul pengenalan suara |
| UART2 | Komunikasi ESP32 dengan VR3 |
| Serial Monitor | Antarmuka konfigurasi dan pengujian |
| Bank System | Mengatur kelompok rekaman suara yang aktif |

---

## 2. Hardware Configuration

### Wiring Configuration

| VR3 | ESP32 | Keterangan |
|---|---|---|
| TX | GPIO 16 (RX2) | Data dari VR3 ke ESP32 |
| RX | GPIO 17 (TX2) | Data dari ESP32 ke VR3 |
| GND | GND | Ground |
| VCC | Sesuai spesifikasi modul | Catu daya |

### Communication Configuration

| Parameter | Configuration |
|---|---|
| Communication | UART |
| UART Interface | Serial2 |
| VR3 Baud Rate | 9600 |
| Serial Monitor | 115200 |
| Data Format | 8N1 |
| RX Pin | GPIO 16 |
| TX Pin | GPIO 17 |

---

## 3. Voice Record Mapping

Sistem menggunakan 17 ID rekaman suara, mulai dari ID 0 sampai ID 16.

| Record ID | Voice Command | Description |
|---:|---|---|
| 0 | GENGGAM | Perintah menggenggam |
| 1 | LEPAS | Perintah melepaskan genggaman |
| 2 | KANAN | Seleksi tangan kanan |
| 3 | KIRI | Seleksi tangan kiri |
| 4 | KEDUANYA | Seleksi kedua tangan |
| 5 | BANK SATU | Perpindahan ke Bank 1 |
| 6 | SATU | Input angka satu |
| 7 | DUA | Input angka dua |
| 8 | TIGA | Input angka tiga |
| 9 | EMPAT | Input angka empat |
| 10 | LIMA | Input angka lima |
| 11 | BANK DUA | Perpindahan ke Bank 2 |
| 12 | ENAM | Input angka enam |
| 13 | TUJUH | Input angka tujuh |
| 14 | DELAPAN | Input angka delapan |
| 15 | SEMBILAN | Input angka sembilan |
| 16 | SEPULUH | Input angka sepuluh |

---

## 4. Voice Training System

Pelatihan dilakukan melalui Serial Monitor menggunakan perintah `sigtrain` atau `train`.

### 4.1 Upload Program to ESP32

1. Hubungkan ESP32 ke komputer menggunakan kabel USB.
2. Buka program melalui Arduino IDE.
3. Pilih board ESP32 yang digunakan.
4. Pilih port COM yang sesuai.
5. Upload program ke ESP32.
6. Buka Serial Monitor dengan baud rate **115200**.

Jika modul VR3 terdeteksi, sistem akan menampilkan pesan:

```text
========================================
 BISCO VR3 TRAINING & TEST SYSTEM
========================================

VR3 MODULE READY
```

### 4.2 Training Using Signature

Gunakan perintah `sigtrain` untuk melatih setiap ID rekaman dengan label tertentu.

Format:

```text
sigtrain <record_id> <signature>
```

Contoh pelatihan:

```text
sigtrain 0 GENGGAM
sigtrain 1 LEPAS
sigtrain 2 KANAN
sigtrain 3 KIRI
sigtrain 4 KEDUANYA

sigtrain 5 BANKSATU
sigtrain 11 BANKDUA

sigtrain 6 SATU
sigtrain 7 DUA
sigtrain 8 TIGA
sigtrain 9 EMPAT
sigtrain 10 LIMA

sigtrain 12 ENAM
sigtrain 13 TUJUH
sigtrain 14 DELAPAN
sigtrain 15 SEMBILAN
sigtrain 16 SEPULUH
```

**Catatan:**
- Signature digunakan sebagai label identifikasi rekaman.
- Panjang signature maksimal 10 karakter.
- Ucapkan perintah sesuai instruksi pelatihan modul VR3.
- Ikuti jumlah pengulangan yang diminta modul hingga proses training selesai.

### 4.3 Training Without Signature

Alternatifnya, gunakan perintah:

```text
train <record_id>
```

Contoh:

```text
train 0
train 1
train 2
```

Metode ini melatih rekaman berdasarkan ID tanpa memberikan signature khusus.

---

## 5. Bank System Configuration

VR3 memiliki keterbatasan jumlah rekaman suara yang dapat dimuat secara bersamaan. Oleh karena itu, program menggunakan sistem bank untuk mengelompokkan perintah suara.

Setiap bank memuat maksimal tujuh rekaman.

### Bank 0 — Main Control

| Record ID | Command |
|---:|---|
| 0 | GENGGAM |
| 1 | LEPAS |
| 2 | KANAN |
| 3 | KIRI |
| 4 | KEDUANYA |
| 5 | BANK SATU |
| 11 | BANK DUA |

### Bank 1 — Number Input 1–5

| Record ID | Command |
|---:|---|
| 0 | GENGGAM |
| 1 | LEPAS |
| 6 | SATU |
| 7 | DUA |
| 8 | TIGA |
| 9 | EMPAT |
| 10 | LIMA |

### Bank 2 — Number Input 6–10

| Record ID | Command |
|---:|---|
| 0 | GENGGAM |
| 1 | LEPAS |
| 12 | ENAM |
| 13 | TUJUH |
| 14 | DELAPAN |
| 15 | SEMBILAN |
| 16 | SEPULUH |

### Bank Switching Logic

Perpindahan bank dilakukan menggunakan perintah suara ketika Bank 0 sedang aktif.

```text
             +----------------+
             |    BANK 0      |
             |  Main Control  |
             +----------------+
                    |
          +---------+---------+
          |                   |
     BANK SATU             BANK DUA
       (ID 5)                (ID 11)
          |                   |
          v                   v
     +----------+        +----------+
     |  BANK 1  |        |  BANK 2  |
     | Number   |        | Number   |
     |   1-5    |        |   6-10   |
     +----------+        +----------+
```

Perintah perpindahan bank:

```text
bank 0
bank 1
bank 2
```

Perintah tersebut dapat digunakan secara langsung melalui Serial Monitor.

---

## 6. Serial Monitor Command Reference

Program menyediakan beberapa perintah untuk mengelola VR3.

| Command | Function |
|---|---|
| `help` | Menampilkan daftar perintah |
| `list` | Menampilkan daftar record suara |
| `sigtrain <id> <name>` | Training dengan signature |
| `train <id>` | Training tanpa signature |
| `record` | Memeriksa seluruh status record |
| `record <id>` | Memeriksa status record tertentu |
| `bank <0/1/2>` | Memilih bank |
| `load <ids>` | Memuat record tertentu |
| `clear` | Membersihkan recognizer aktif |
| `vr` | Memeriksa status recognizer |
| `test` | Mengaktifkan pengujian pengenalan suara |
| `stop` | Menghentikan pengujian |
 
### Example Usage

Memeriksa daftar perintah:

```text
help
```

Memeriksa status seluruh record:

```text
record
```

Memeriksa satu record:

```text
record 0
```

Memuat Bank 0:

```text
bank 0
```

Memeriksa recognizer:

```text
vr
```

Memulai pengujian:

```text
test
```

Menghentikan pengujian:

```text
stop
```

---

## 7. Operational Workflow

Urutan penggunaan sistem VR3:

```text
      START
        |
        v
   Upload Program
        |
        v
   Initialize ESP32
        |
        v
   Detect VR3 Module
        |
        v
   Train Voice Records
        |
        v
   Check Training Status
        |
        v
   Load Selected Bank
        |
        v
   Check Recognizer
        |
        v
   Start Voice Testing
        |
        v
   Voice Recognition
        |
        v
   Display Detection Result
        |
        v
       END
```

### Recommended Training Sequence

1. Upload program ke ESP32.
2. Pastikan VR3 terdeteksi.
3. Latih seluruh record menggunakan `sigtrain`.
4. Periksa status setiap record menggunakan `record`.
5. Aktifkan Bank 0 menggunakan `bank 0`.
6. Periksa record yang berhasil dimuat menggunakan `vr`.
7. Jalankan `test`.
8. Ucapkan perintah suara yang telah dilatih.
9. Amati hasil deteksi melalui Serial Monitor.
10. Uji perpindahan Bank 1 dan Bank 2.

---

## 8. Troubleshooting

| Problem | Possible Cause | Solution |
|---|---|---|
| VR3 MODULE NOT DETECTED | Wiring atau catu daya bermasalah | Periksa TX, RX, GND, dan VCC |
| Record UNTRAINED | Record belum berhasil dilatih | Ulangi proses `sigtrain` |
| Record gagal dimuat | Record belum dilatih atau recognizer penuh | Periksa status record dan jumlah slot |
| Voice tidak terdeteksi | Rekaman belum dimuat | Jalankan `bank 0`, `bank 1`, atau `bank 2` |
| Test tidak berjalan | Belum ada bank aktif | Muat bank terlebih dahulu |
| Recognition tidak stabil | Kualitas rekaman atau kondisi suara | Lakukan training ulang dengan pengucapan yang konsisten |
| Bank tidak berpindah | Perintah bank tidak dikenali atau Bank 0 tidak aktif | Aktifkan Bank 0 dan uji kembali |

**Important Notes:**

- Setelah ESP32 di-reset, recognizer perlu dimuat kembali menggunakan perintah bank.
- Perintah `clear` membersihkan record yang sedang dimuat pada recognizer, bukan perintah untuk menghapus seluruh proses training.
- Setiap bank memiliki maksimal tujuh record dalam konfigurasi program ini.
- Gunakan lingkungan pengujian yang relatif tenang untuk memperoleh hasil pengenalan yang lebih konsisten.

---

## 9. Project Development

Program ini merupakan tahap pengembangan awal sistem pengenalan suara untuk BISCO Prosthetic Hand.

Tahapan pengembangan selanjutnya meliputi:

1. Integrasi hasil pengenalan suara dengan ESP32 Gateway.
2. Pengiriman perintah melalui ESP-NOW.
3. Integrasi dengan ESP32 Master dan Slave.
4. Pemetaan perintah suara terhadap gerakan tangan prostetik bilateral.
5. Pengujian performa pengenalan suara dan respons aktuator.

**Current Development Status:**

Program ini masih berfokus pada proses training, pengelolaan bank, dan pengujian pengenalan suara secara mandiri melalui Serial Monitor. Hasil pengenalan belum dikirimkan ke sistem aktuator prostetik melalui ESP-NOW.

---

**Developed by BISCO UNAIR — Biomedical Instrumentation Study Community**

*BISCO Prosthetic Hand Development Project*

