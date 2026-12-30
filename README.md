# BISCO UNAIR — Biomedical Instrumentation Study Community

Repositori resmi **BISCO UNAIR (Biomedical Instrumentation Study Community)**, komunitas studi dan riset instrumentasi biomedis di bawah naungan Himpunan Mahasiswa Teknik Biomedis (HMTB) Universitas Airlangga.

Repositori ini menghimpun seluruh kode sumber perangkat lunak (*mobile app*) maupun *firmware* mikrokontroler untuk sistem kontrol dan antarmuka perangkat prostetik bilateral (kiri dan kanan).

---

## 📁 Struktur Direktori

```text
Bisco_Unair/
├── bisvara/                        # Aplikasi mobile (Flutter) sebagai control & mode selector prostetik
└── source_code/                    # Firmware mikrokontroler sistem prostetik bilateral
    ├── esp_master_kiri/            # Kode utama ESP Master untuk pengendalian sisi kiri
    ├── esp_master_kanan/           # Kode utama ESP Master untuk pengendalian sisi kanan
    ├── waveshare_kiri/             # Kode utama board Waveshare untuk modul/display sisi kiri
    └── waveshare_kanan/            # Kode utama board Waveshare untuk modul/display sisi kanan
