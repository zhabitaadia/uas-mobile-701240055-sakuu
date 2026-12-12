import 'package:intl/intl.dart';

// Mengubah angka jadi format rupiah, contoh: 25000 -> Rp 25.000
String formatRupiah(int angka) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(angka);
}

// Mengubah tanggal jadi teks, contoh: 13 Des 2026
String formatTanggal(DateTime tanggal) {
  return DateFormat('d MMM yyyy', 'id_ID').format(tanggal);
}

// Daftar kategori yang tersedia
const List<String> kategoriPengeluaran = [
  'Makanan',
  'Transport',
  'Kuliah',
  'Hiburan',
  'Belanja',
  'Lainnya',
];

const List<String> kategoriPemasukan = [
  'Uang saku',
  'Gaji',
  'Hadiah',
  'Lainnya',
];