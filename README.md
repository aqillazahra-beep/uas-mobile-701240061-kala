# Kala

**Kala** (arti: waktu) adalah aplikasi mobile Flutter untuk mengingatkan jadwal ibadah dan kegiatan harian. Tagline: *"Setiap waktu, ada makna."*

## Masalah yang diselesaikan
Jadwal salat, ibadah sunnah, dan kegiatan harian sering terlewat karena hanya diingat atau ditulis terpisah. Kala menyatukan semuanya dalam satu jadwal mingguan, mengingatkan lewat notifikasi pada jamnya, dan menunjukkan progres harian.

## Identitas
| | |
|---|---|
| Nama | Aqilla Taslamiyah Zahra |
| NIM | 701240061 |
| Kelas | SI 5 (SI 5B) |
| Mata kuliah | Pemrograman Mobile (SIF65005) |
| Dosen pengampu | Ahmad Nasukha, S.Hum., M.S.I |

## Fitur
- Jadwal ibadah dan kegiatan harian per hari (Senin-Minggu) dengan jam
- Tambah, lihat, ubah, dan hapus kegiatan (dengan dialog konfirmasi hapus)
- Form dengan validasi (nama, jam, minimal satu hari)
- Tandai selesai dan progres harian
- Notifikasi pengingat mingguan pada jam kegiatan
- Riwayat dan ringkasan 7 hari terakhir
- Template kegiatan siap pakai (salat wajib, ibadah sunnah, kegiatan harian)
- Penyimpanan permanen di SQLite
- Tampilan loading, data kosong, dan galat

## Screenshot
| | | |
|---|---|---|
| ![Beranda kosong](screenshots/01_beranda_kosong.png) | ![Template](screenshots/02_template.png) | ![Beranda terisi](screenshots/03_beranda_terisi.png) |
| Beranda (kosong) | Template kegiatan | Beranda (terisi) |
| ![Riwayat](screenshots/04_riwayat.png) | ![Form validasi](screenshots/05_form_validasi.png) | ![Detail](screenshots/06_detail.png) |
| Riwayat 7 hari | Form dengan validasi | Detail kegiatan |
| ![Dialog hapus](screenshots/07_dialog_hapus.png) | ![Notifikasi](screenshots/08_notifikasi.png) | |
| Dialog konfirmasi hapus | Notifikasi pengingat | |

## Teknologi dan paket
- Flutter 3.47.9, Dart 3.13.7 (null safety, Material 3)
- State management: [`provider`](https://pub.dev/packages/provider)
- Database lokal: [`sqflite`](https://pub.dev/packages/sqflite) dan [`path`](https://pub.dev/packages/path)
- Notifikasi: [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) dan [`timezone`](https://pub.dev/packages/timezone)
- Format tanggal: [`intl`](https://pub.dev/packages/intl)
- Ikon aplikasi: [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons)

## Struktur folder
```
lib/
 ├─ data/        template kegiatan
 ├─ models/      Kegiatan, Riwayat
 ├─ providers/   KegiatanProvider
 ├─ screens/     beranda, form, detail, riwayat, template
 ├─ services/    database_service, notifikasi_service
 └─ widgets/     kegiatan_card
```

## Cara menjalankan
1. Pasang [Flutter](https://docs.flutter.dev/get-started/install) dan sambungkan HP Android (Debugging USB aktif) atau jalankan emulator.
2. Unduh dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan:
   ```bash
   flutter run
   ```
4. Membuat APK release:
   ```bash
   flutter build apk --release
   ```

Aplikasi tidak memakai login dan tidak butuh konfigurasi Firebase atau API.

## Unduh dan video
- APK release: [Kala_701240061_v1.0.0.apk](https://github.com/aqillazahra-beep/uas-mobile-701240061-kala/releases/download/v1.0.0/Kala_701240061_v1.0.0.apk)
- Video penjelasan: *(tautan YouTube/Google Drive, diisi setelah video diunggah)*

## Sumber aset dan pustaka
- Logo dan ikon aplikasi: dibuat dengan Adobe Express (Logo Maker), adobe.com
- Gambar latar Beranda: dibuat dengan fitur pembuatan gambar AI dari Adobe, adobe.com
- Semua paket dari pub.dev tercantum di bagian Teknologi

## Pengujian perangkat
Diuji di Realme C11 (RMX2185), Android 10.
