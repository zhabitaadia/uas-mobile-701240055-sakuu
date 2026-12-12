import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/transaksi.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sakuu.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transaksi (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT NOT NULL,
            jumlah INTEGER NOT NULL,
            jenis TEXT NOT NULL,
            kategori TEXT NOT NULL,
            tanggal TEXT NOT NULL,
            catatan TEXT
          )
        ''');
      },
    );
  }

  // CREATE
  Future<int> insertTransaksi(Transaksi transaksi) async {
    final db = await database;
    final data = transaksi.toMap()..remove('id');
    return db.insert('transaksi', data);
  }

  // READ
  Future<List<Transaksi>> getAllTransaksi() async {
    final db = await database;
    final hasil = await db.query('transaksi', orderBy: 'tanggal DESC');
    return hasil.map((map) => Transaksi.fromMap(map)).toList();
  }

  // UPDATE
  Future<int> updateTransaksi(Transaksi transaksi) async {
    final db = await database;
    return db.update(
      'transaksi',
      transaksi.toMap(),
      where: 'id = ?',
      whereArgs: [transaksi.id],
    );
  }

  // DELETE
  Future<int> deleteTransaksi(int id) async {
    final db = await database;
    return db.delete('transaksi', where: 'id = ?', whereArgs: [id]);
  }
}