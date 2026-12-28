![reLoop, ubah sampah jadi hadiah](banner/banner-baru.jpg)

# reLoop

Aplikasi bank sampah khusus elektronik. Setor HP rusak, kabel, atau baterai bekas ke bank sampah terdekat, kumpulkan poinnya, lalu tukar dengan pulsa, token listrik, saldo e-wallet, atau sembako.

> **Masih prototipe.** Aplikasi ini belum terhubung ke server. Nama bank sampah, peta, nilai poin, dan voucher di dalamnya hanya contoh.

## Coba aplikasinya

1. Unduh `reLoop.apk` dari halaman [Releases](../../releases/latest).
2. Buka file itu di HP Android (7.0 ke atas) dan izinkan pemasangan dari sumber tidak dikenal.
3. Masuk dengan nomor apa saja yang diawali 0 dan kata sandi apa saja, atau daftar akun baru.

## Fitur

- **Setor barang:** pilih barang, pilih bank sampah yang menerimanya, lalu tunjukkan kode QR ke petugas.
- **Lokasi:** peta contoh dengan filter buka sekarang, terima baterai, terima TV & monitor, dan bisa dijemput.
- **Tukar poin:** empat hadiah, masing-masing dengan animasi maskotnya sendiri.
- **Riwayat:** semua setoran dan penukaran, termasuk yang masih menunggu dicek petugas.
- **Profil:** ganti foto, dan ganti nama, nomor HP, atau email dengan kode verifikasi.
- **Tema terang dan gelap.**

## Menjalankan dari kode

Butuh Flutter 3.41 atau lebih baru.

```sh
cd reloop
flutter pub get
flutter run
```

Menjalankan tes dan membuat APK:

```sh
flutter test
flutter build apk --release
```

Prototipe HTML-nya tidak perlu dipasang. Buka saja `index.html` di Chrome atau Edge.

## Isi repo

| Folder | Isi |
|---|---|
| `reloop/` | Aplikasi Flutter |
| `index.html` | Prototipe HTML yang menjadi acuan desain |
| `preview/` | Sumber video preview 15 detik: animasi, musik, dan skrip render |
| `banner/` | Banner dan tangkapan layar |

## Yang belum ada

- Kata sandi belum dicek.
- Kode verifikasi tampil di layar karena belum ada pengiriman SMS atau email.
- Poin masuk lewat tombol demo, karena aplikasi untuk petugas belum dibuat.

## Lisensi font

Plus Jakarta Sans memakai [SIL Open Font License](reloop/assets/fonts/OFL.txt).
