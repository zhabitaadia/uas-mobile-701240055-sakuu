import 'package:flutter_test/flutter_test.dart';
import 'package:sakuu/models/transaksi.dart';

void main() {
  group('Model Transaksi', () {
    final tanggal = DateTime(2026, 12, 13);

    test('toMap menghasilkan data yang benar', () {
      final t = Transaksi(
        id: 1,
        judul: 'Makan siang',
        jumlah: 18000,
        jenis: 'pengeluaran',
        kategori: 'Makanan',
        tanggal: tanggal,
        catatan: 'Warteg',
      );

      final map = t.toMap();

      expect(map['id'], 1);
      expect(map['judul'], 'Makan siang');
      expect(map['jumlah'], 18000);
      expect(map['jenis'], 'pengeluaran');
      expect(map['kategori'], 'Makanan');
      expect(map['tanggal'], tanggal.toIso8601String());
      expect(map['catatan'], 'Warteg');
    });

    test('fromMap mengembalikan objek yang sama dengan toMap', () {
      final asli = Transaksi(
        id: 2,
        judul: 'Uang saku',
        jumlah: 1500000,
        jenis: 'pemasukan',
        kategori: 'Uang saku',
        tanggal: tanggal,
      );

      final hasil = Transaksi.fromMap(asli.toMap());

      expect(hasil.id, asli.id);
      expect(hasil.judul, asli.judul);
      expect(hasil.jumlah, asli.jumlah);
      expect(hasil.jenis, asli.jenis);
      expect(hasil.kategori, asli.kategori);
      expect(hasil.tanggal, asli.tanggal);
      expect(hasil.catatan, '');
    });

    test('isPemasukan bernilai benar sesuai jenis', () {
      final masuk = Transaksi(
        judul: 'Gaji',
        jumlah: 100000,
        jenis: 'pemasukan',
        kategori: 'Gaji',
        tanggal: tanggal,
      );
      final keluar = Transaksi(
        judul: 'Jajan',
        jumlah: 5000,
        jenis: 'pengeluaran',
        kategori: 'Makanan',
        tanggal: tanggal,
      );

      expect(masuk.isPemasukan, true);
      expect(keluar.isPemasukan, false);
    });
  });
}