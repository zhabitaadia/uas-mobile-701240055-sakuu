# Sakuu

Aplikasi pencatat keuangan pribadi untuk mahasiswa, dibuat dengan Flutter.

## Masalah yang diselesaikan

Uang saku mahasiswa sering habis tanpa tahu ke mana perginya. Sakuu membantu mencatat pemasukan dan pengeluaran, mengelompokkannya per kategori, dan melihat ringkasan bulanannya.

## Identitas

| | |
|---|---|
| Nama | Zhabita Adia Nopitri |
| NIM | 701240055 |
| Kelas | 5B Sistem Informasi |
| Mata kuliah | Pemrograman Mobile (SIF65005) |
| Dosen pengampu | Ahmad Nasukha, S.Hum., M.S.I |
| Kampus | UIN Sulthan Thaha Saifuddin Jambi |

## Fitur

- Catat pemasukan dan pengeluaran (tambah, lihat, ubah, hapus)
- Validasi form (judul wajib, jumlah harus lebih dari 0, hanya angka)
- Dialog konfirmasi sebelum menghapus transaksi
- Kategori transaksi (makanan, transport, kuliah, dan lainnya)
- Saldo, total pemasukan, dan total pengeluaran di Beranda
- Pencarian transaksi berdasarkan judul
- Filter berdasarkan jenis dan kategori
- Ringkasan bulanan dengan rincian pengeluaran per kategori
- Data tersimpan permanen di SQLite
- Tampilan untuk keadaan memuat, data kosong, dan galat

## Screenshot

| Beranda | Form (validasi) | Detail |
|---|---|---|
| ![Beranda](screenshots/01_beranda.jpg) | ![Form validasi](screenshots/02_form_validasi.jpg) | ![Detail](screenshots/03_detail.jpg) |

| Dialog hapus | Semua transaksi | Ringkasan |
|---|---|---|
| ![Dialog hapus](screenshots/04_dialog_hapus.jpg) | ![Semua transaksi](screenshots/05_semua_transaksi.jpg) | ![Ringkasan](screenshots/06_ringkasan.jpg) |

## Teknologi dan paket

- Flutter 3.x dan Dart 3.x (Material 3)
- State management: `provider` 6.1.6
- Database lokal: `sqflite` 2.4.7 dan `path` 1.9.1
- Format tanggal dan rupiah: `intl` 0.20.3
- Pembuat ikon aplikasi: `flutter_launcher_icons` 0.14.4 (dev dependency)

## Sumber aset dan pemakaian AI

- Ikon aplikasi dibuat dengan bantuan AI (Claude).
- Ikon di dalam aplikasi memakai Material Icons bawaan Flutter.
- Alat bantu AI (Claude) dipakai untuk belajar dan membantu menulis kode. Rincian bagian yang dibantu AI ada di lampiran laporan.

## Struktur folder

```
lib/
  main.dart
  helpers.dart
  models/        class model Transaksi
  providers/     TransaksiProvider (state management)
  services/      DatabaseHelper (SQLite)
  screens/       halaman aplikasi
  widgets/
test/            unit test model Transaksi
```

## Cara menjalankan proyek

1. Pasang Flutter dan sambungkan HP Android (USB debugging menyala) atau emulator.
2. Unduh proyek ini, lalu buka foldernya di terminal.
3. Jalankan:

```
flutter pub get
flutter run
```

Aplikasi tidak memakai server atau Firebase, jadi tidak perlu konfigurasi tambahan.

Untuk membuat APK release:

```
flutter build apk --release
```

## Unduh dan video

- Unduh APK: [Sakuu_701240055_v1.0.0.apk](https://github.com/zhabitaadia/uas-mobile-701240055-sakuu/releases/tag/v1.0.0)
- Video penjelasan: (tautan menyusul)