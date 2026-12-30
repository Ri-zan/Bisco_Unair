# Source Code — Arsitektur Kontrol Prostetik Bilateral (BISCO UNAIR)

Folder ini berisi *firmware* dan kode sumber utama untuk sistem kendali prostetik bilateral (kiri dan kanan) dengan topologi **hub-and-spoke / gateway** berbasis **BLE**, **UART2**, **MUX**, dan **ESP-NOW**[cite: 1].

---

## 📐 Arsitektur Sistem

```text
   [APLIKASI]             [VR3]             [(SARUNG TANGAN KANAN)]
     (BLE)              (UART2)               FLEX KANAN (MUX)
        \                   |                        /
         \                  |                       /
          v                 v                      v
[MASTER FLEX KIRI] --(ESP-NOW)--> [GATEWAY + MASTER KANAN]
 8C:94:DF:6C:A3:34                 94:54:C5:AF:16:34
 (Sarung Tangan Kiri)                 (MODE SELECTOR)
                                      /             \
                             ESP-NOW OUTPUT     ESP-NOW OUTPUT
                                    /                 \
                                   v                   v
                            [SLAVE KANAN]         [SLAVE KIRI]
                          28:05:A5:C2:A8:E4   28:05:A5:C2:A8:44
                            Servo ID 1–5        Servo ID 6–10
```[cite: 1]

---

## 📁 Struktur Direktori (Rekomendasi)

```text
source_code/
├── gateway_master_kanan/     # Gateway utama, BLE/UART2/MUX receiver, mode selector & ESP-NOW broadcaster
├── master_flex_kiri/         # Akuisisi flex sensor sarung tangan kiri & pengirim ESP-NOW
├── slave_kanan/              # Eksekutor aktuasi sisi kanan (Servo ID 1–5)
└── slave_kiri/               # Eksekutor aktuasi sisi kiri (Servo ID 6–10)
```[cite: 1]

> Catatan: Jika board *slave* pada implementasi Anda menggunakan unit Waveshare (kiri/kanan), sesuaikan nama folder/dokumentasi internalnya dengan mapping MAC Address di bawah ini[cite: 1].

---

## 🧩 Detail Node & MAC Address

| Node | Peran Utama | MAC Address | Antarmuka / Protokol | Target / Output |
| :--- | :--- | :--- | :--- | :--- |
| **Gateway + Master Kanan** | Pusat kendali (*gateway*), `MODE SELECTOR`, agregasi input | `94:54:C5:AF:16:34` | BLE, UART2, MUX, ESP-NOW | Broadcast perintah ke Slave Kanan & Kiri |
| **Master Flex Kiri** | Pembacaan sensor flex pada sarung tangan kiri | `8C:94:DF:6C:A3:34` | ESP-NOW (TX) | Mengirim data flex kiri ke Gateway |
| **Slave Kanan** | Pengendali aktuator/servo sisi kanan | `28:05:A5:C2:A8:E4` | ESP-NOW (RX) | **Servo ID 1–5** |
| **Slave Kiri** | Pengendali aktuator/servo sisi kiri | `28:05:A5:C2:A8:44` | ESP-NOW (RX) | **Servo ID 6–10** |[cite: 1]

---

## 🔌 Alur Input & Komunikasi

1. **Input ke Gateway + Master Kanan (`94:54:C5:AF:16:34`):**
   * **Aplikasi (BLE):** Perintah kontrol, konfigurasi, atau pemilihan mode dari aplikasi **Bisvara**.
   * **VR3 (UART2):** Input serial/modul eksternal melalui jalur `UART2`.
   * **Flex Kanan (MUX):** Pembacaan sensor *flex* sarung tangan kanan melalui multiplexer (`MUX`).
   * **Master Flex Kiri (`8C:94:DF:6C:A3:34`):** Data sensor *flex* sarung tangan kiri dikirim secara nirkabel via **ESP-NOW**.
2. **Pemrosesan & Seleksi Mode:**
   * `GATEWAY + MASTER KANAN` menjalankan `MODE SELECTOR` untuk menentukan payload/sudut aktuasi akhir berdasarkan sumber input dan mode aktif.
3. **Output Aktuasi (ESP-NOW Output):**
   * Payload sisi kanan dikirim ke `SLAVE KANAN` (`28:05:A5:C2:A8:E4`) untuk menggerakkan **Servo ID 1–5**.
   * Payload sisi kiri dikirim ke `SLAVE KIRI` (`28:05:A5:C2:A8:44`) untuk menggerakkan **Servo ID 6–10**.[cite: 1]

---

## ⚙️ Konfigurasi & Standar Pengembangan

* **Konsistensi MAC Address:** Simpan MAC Address tiap node pada file konfigurasi terpusat (misalnya `config.h`) agar tidak terjadi salah *peer* saat pairing ESP-NOW[cite: 1].
* **Penamaan Servo:** Jaga pemetaan ID tetap konsisten (`1–5` untuk kanan, `6–10` untuk kiri) guna mencegah konflik aktuasi saat pengujian bilateral[cite: 1].
* **Kalibrasi Sensor:** Dokumentasikan nilai *min/max* ADC untuk `FLEX KANAN (MUX)` dan `MASTER FLEX KIRI` sebelum integrasi penuh dengan `MODE SELECTOR`[cite: 1].
* **Keamanan Fail-Safe:** Tambahkan *timeout* paket ESP-NOW dan batas sudut maksimum/minimum servo pada masing-masing *slave*.

---

## 🚀 Workflow Flash & Testing

1. **Flash Slave terlebih dahulu** (`slave_kanan` dan `slave_kiri`) lalu verifikasi *serial monitor* bahwa ESP-NOW siap menerima paket[cite: 1].
2. **Flash Master Flex Kiri** (`8C:94:DF:6C:A3:34`) dan pastikan pengiriman ke gateway stabil[cite: 1].
3. **Flash Gateway + Master Kanan** (`94:54:C5:AF:16:34`), lalu uji satu per satu jalur input: `BLE` → `UART2` → `MUX` → `ESP-NOW`[cite: 1].
4. **Uji terintegrasi** menggunakan aplikasi **Bisvara** sambil memantau respons Servo ID `1–10`[cite: 1].
