import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers.dart';
import '../providers/transaksi_provider.dart';
import 'form_transaksi_screen.dart';

class DetailTransaksiScreen extends StatelessWidget {
  // Yang dikirim antarhalaman cukup id-nya.
  // Datanya diambil dari Provider, jadi selalu yang terbaru.
  final int transaksiId;

  const DetailTransaksiScreen({super.key, required this.transaksiId});

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text('Transaksi yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true && context.mounted) {
      await context.read<TransaksiProvider>().hapusTransaksi(transaksiId);
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransaksiProvider>();
    final t = provider.daftar.where((x) => x.id == transaksiId).firstOrNull;

    // Transaksi sudah tidak ada (misalnya baru dihapus)
    if (t == null) {
      return Scaffold(appBar: AppBar(title: const Text('Detail')));
    }

    final warna = t.isPemasukan ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail transaksi'),
        actions: [
          IconButton(
            tooltip: 'Ubah',
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FormTransaksiScreen(transaksi: t),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete),
            onPressed: () => _konfirmasiHapus(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${t.isPemasukan ? '+' : '-'}${formatRupiah(t.jumlah)}',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
          const SizedBox(height: 4),
          Text(t.judul, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 24),
          _baris('Jenis', t.isPemasukan ? 'Pemasukan' : 'Pengeluaran'),
          _baris('Kategori', t.kategori),
          _baris('Tanggal', formatTanggal(t.tanggal)),
          _baris('Catatan', t.catatan.isEmpty ? '-' : t.catatan),
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(child: Text(nilai)),
        ],
      ),
    );
  }
}