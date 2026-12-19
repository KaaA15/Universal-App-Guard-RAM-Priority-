# Universal-App-Guard-RAM-Priority-

Modul KernelSU / KernelSU Next untuk Android 15–17 yang mengatur prioritas aplikasi aktif, standby bucket (`rare`), deteksi aplikasi sistem/GMS, dan rekomendasi pembatasan lewat WebUI.

## Fitur Utama
- Pengaturan prioritas memori untuk aplikasi yang sedang aktif.
- Manajemen *standby bucket* (`rare`) untuk menekan proses latar belakang berlebih.
- Deteksi aplikasi sistem dan Google Mobile Services (GMS) agar tidak sembarangan dibatasi.
- Antarmuka kontrol melalui `webroot/`.

## Kompatibilitas
- **Root manager:** KernelSU / KernelSU Next.
- **OS:** Android 15–17.
- **Catatan:** Hasil tiap perangkat bisa berbeda tergantung skin/ROM dan kebijakan *thermal/LMKD*.

## Instalasi
1. Buka menu **Releases** dan unduh file `.zip` versi terbaru (misalnya `v1.2.0`).
2. Flash modul melalui manajer KernelSU / KernelSU Next.
3. Reboot perangkat lalu cek status layanan dan WebUI.

## Disclaimer & Risiko
- Pembatasan agresif pada proses latar belakang atau GMS dapat memicu notifikasi telat, *kill* aplikasi saat multitasking berat, atau *bootloop* pada konfigurasi tertentu.
- Pastikan ada jalur pemulihan (seperti menonaktifkan modul saat *boot* jika didukung) sebelum melakukan *tuning* ekstrem.

## Changelog
- **v1.2.0:** Rilis awal paket modul dan WebUI.

## Lisensi
Dilindungi hak cipta pembuatnya di bawah lisensi **GPL-3.0** (lihat berkas `LICENSE`).
