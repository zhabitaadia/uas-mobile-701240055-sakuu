class Transaksi {
  final int? id;
  final String judul;
  final int jumlah;
  final String jenis; // 'pemasukan' atau 'pengeluaran'
  final String kategori;
  final DateTime tanggal;
  final String catatan;

  Transaksi({
    this.id,
    required this.judul,
    required this.jumlah,
    required this.jenis,
    required this.kategori,
    required this.tanggal,
    this.catatan = '',
  });

  bool get isPemasukan => jenis == 'pemasukan';

  // Objek -> Map (untuk disimpan ke SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'jumlah': jumlah,
      'jenis': jenis,
      'kategori': kategori,
      'tanggal': tanggal.toIso8601String(),
      'catatan': catatan,
    };
  }

  // Map -> Objek (untuk dibaca dari SQLite)
  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'] as int?,
      judul: map['judul'] as String,
      jumlah: map['jumlah'] as int,
      jenis: map['jenis'] as String,
      kategori: map['kategori'] as String,
      tanggal: DateTime.parse(map['tanggal'] as String),
      catatan: (map['catatan'] as String?) ?? '',
    );
  }
}