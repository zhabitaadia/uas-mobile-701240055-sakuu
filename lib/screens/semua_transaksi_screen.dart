import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers.dart';
import '../models/transaksi.dart';
import '../providers/transaksi_provider.dart';
import 'detail_transaksi_screen.dart';

const _hijau = Color(0xFF1F6B3A);
const _merah = Color(0xFFC0392B);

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

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Makanan':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_bus;
      case 'Kuliah':
        return Icons.school;
      case 'Hiburan':
        return Icons.sports_esports;
      case 'Belanja':
        return Icons.shopping_bag;
      case 'Uang saku':
        return Icons.account_balance_wallet;
      case 'Gaji':
        return Icons.payments;
      case 'Hadiah':
        return Icons.card_giftcard;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransaksiProvider>();
    final hasil = _saring(provider.daftar);

    return Scaffold(
      body: Column(
        children: [
          _header(),
          const SizedBox(height: 12),
          _barisChip(
            [
              _chip('Semua', _jenis == 'semua',
                  () => setState(() => _jenis = 'semua')),
              _chip('Pemasukan', _jenis == 'pemasukan',
                  () => setState(() => _jenis = 'pemasukan')),
              _chip('Pengeluaran', _jenis == 'pengeluaran',
                  () => setState(() => _jenis = 'pengeluaran')),
            ],
          ),
          const SizedBox(height: 4),
          _barisChip(
            [
              _chip('Semua kategori', _kategori == null,
                  () => setState(() => _kategori = null)),
              ..._semuaKategori.map(
                (k) => _chip(k, _kategori == k,
                    () => setState(() => _kategori = k)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(child: _daftar(hasil)),
        ],
      ),
    );
  }

  // Header hijau berisi judul dan kolom pencarian
  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 20),
      decoration: const BoxDecoration(
        color: _hijau,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Kembali',
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  'Semua transaksi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Cari judul transaksi',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (nilai) => setState(() => _kataKunci = nilai),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barisChip(List<Widget> anak) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: anak
            .map((c) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: c,
                ))
            .toList(),
      ),
    );
  }

  Widget _chip(String label, bool aktif, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: aktif,
      onSelected: (_) => onTap(),
      selectedColor: _hijau,
      backgroundColor: Colors.white,
      showCheckmark: false,
      labelStyle: TextStyle(color: aktif ? Colors.white : Colors.black87),
    );
  }

  Widget _daftar(List<Transaksi> hasil) {
    if (hasil.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 56, color: Colors.grey),
            SizedBox(height: 8),
            Text('Tidak ada transaksi yang cocok.'),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListView.separated(
        itemCount: hasil.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, indent: 72, endIndent: 16),
        itemBuilder: (context, index) {
          final t = hasil[index];
          return ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: t.isPemasukan
                  ? const Color(0xFFE3F3E8)
                  : const Color(0xFFFDE8E6),
              child: Icon(
                _ikonKategori(t.kategori),
                color: t.isPemasukan ? _hijau : _merah,
              ),
            ),
            title: Text(t.judul),
            subtitle: Text('${t.kategori} • ${formatTanggal(t.tanggal)}'),
            trailing: Text(
              '${t.isPemasukan ? '+' : '-'}${formatRupiah(t.jumlah)}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: t.isPemasukan ? _hijau : _merah,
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
      ),
    );
  }
}