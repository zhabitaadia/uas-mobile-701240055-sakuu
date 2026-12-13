import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers.dart';
import '../models/transaksi.dart';
import '../providers/transaksi_provider.dart';
import 'detail_transaksi_screen.dart';

class SemuaTransaksiScreen extends StatefulWidget {
  const SemuaTransaksiScreen({super.key});

  @override
  State<SemuaTransaksiScreen> createState() => _SemuaTransaksiScreenState();
}

class _SemuaTransaksiScreenState extends State<SemuaTransaksiScreen> {
  String _kataKunci = '';
  String _jenis = 'semua'; // 'semua', 'pemasukan', 'pengeluaran'
  String? _kategori; // null = semua kategori

  // Gabungan kategori pemasukan dan pengeluaran, tanpa duplikat
  List<String> get _semuaKategori =>
      {...kategoriPengeluaran, ...kategoriPemasukan}.toList();

  List<Transaksi> _saring(List<Transaksi> daftar) {
    return daftar.where((t) {
      final cocokJenis = _jenis == 'semua' || t.jenis == _jenis;
      final cocokKategori = _kategori == null || t.kategori == _kategori;
      final cocokKata = _kataKunci.isEmpty ||
          t.judul.toLowerCase().contains(_kataKunci.toLowerCase());
      return cocokJenis && cocokKategori && cocokKata;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransaksiProvider>();
    final hasil = _saring(provider.daftar);

    return Scaffold(
      appBar: AppBar(title: const Text('Semua transaksi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari judul transaksi',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (nilai) => setState(() => _kataKunci = nilai),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _chipJenis('Semua', 'semua'),
                const SizedBox(width: 8),
                _chipJenis('Pemasukan', 'pemasukan'),
                const SizedBox(width: 8),
                _chipJenis('Pengeluaran', 'pengeluaran'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Semua kategori'),
                  selected: _kategori == null,
                  onSelected: (_) => setState(() => _kategori = null),
                ),
                ..._semuaKategori.map(
                  (k) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(k),
                      selected: _kategori == k,
                      onSelected: (_) => setState(() => _kategori = k),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 24),
          Expanded(child: _buildDaftar(hasil)),
        ],
      ),
    );
  }

  Widget _chipJenis(String label, String nilai) {
    return ChoiceChip(
      label: Text(label),
      selected: _jenis == nilai,
      onSelected: (_) => setState(() => _jenis = nilai),
    );
  }

  Widget _buildDaftar(List<Transaksi> hasil) {
    if (hasil.isEmpty) {
      return const Center(
        child: Text('Tidak ada transaksi yang cocok.'),
      );
    }

    return ListView.builder(
      itemCount: hasil.length,
      itemBuilder: (context, index) {
        final t = hasil[index];
        return ListTile(
          title: Text(t.judul),
          subtitle: Text('${t.kategori} • ${formatTanggal(t.tanggal)}'),
          trailing: Text(
            '${t.isPemasukan ? '+' : '-'}${formatRupiah(t.jumlah)}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: t.isPemasukan ? Colors.green : Colors.red,
            ),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailTransaksiScreen(transaksiId: t.id!),
              ),
            );
          },
        );
      },
    );
  }
}