import 'package:flutter/foundation.dart';

import '../models/transaksi.dart';
import '../services/database_helper.dart';

class TransaksiProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Transaksi> _daftar = [];
  bool _isLoading = false;
  String? _error;

  List<Transaksi> get daftar => _daftar;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalPemasukan => _daftar
      .where((t) => t.isPemasukan)
      .fold(0, (jumlah, t) => jumlah + t.jumlah);

  int get totalPengeluaran => _daftar
      .where((t) => !t.isPemasukan)
      .fold(0, (jumlah, t) => jumlah + t.jumlah);

  int get saldo => totalPemasukan - totalPengeluaran;

  // READ
  Future<void> muatTransaksi() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _daftar = await _db.getAllTransaksi();
    } catch (e) {
      _error = 'Gagal memuat data. Coba lagi.';
    }

    _isLoading = false;
    notifyListeners();
  }

  // CREATE
  Future<void> tambahTransaksi(Transaksi transaksi) async {
    await _db.insertTransaksi(transaksi);
    await muatTransaksi();
  }

  // UPDATE
  Future<void> ubahTransaksi(Transaksi transaksi) async {
    await _db.updateTransaksi(transaksi);
    await muatTransaksi();
  }

  // DELETE
  Future<void> hapusTransaksi(int id) async {
    await _db.deleteTransaksi(id);
    await muatTransaksi();
  }
}