import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../helpers.dart';
import '../providers/transaksi_provider.dart';

class RingkasanScreen extends StatefulWidget {
  const RingkasanScreen({super.key});

  @override
  State<RingkasanScreen> createState() => _RingkasanScreenState();
}

class _RingkasanScreenState extends State<RingkasanScreen> {
  // Bulan yang sedang dilihat (tanggal selalu tanggal 1)
  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);

  void _geserBulan(int selisih) {
    setState(() {
      _bulan = DateTime(_bulan.year, _bulan.month + selisih);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransaksiProvider>();

    // Ambil transaksi pada bulan yang dipilih saja
    final bulanIni = provider.daftar
        .where((t) =>
            t.tanggal.year == _bulan.year && t.tanggal.month == _bulan.month)
        .toList();

    final pemasukan = bulanIni
        .where((t) => t.isPemasukan)
        .fold(0, (jumlah, t) => jumlah + t.jumlah);
    final pengeluaran = bulanIni
        .where((t) => !t.isPemasukan)
        .fold(0, (jumlah, t) => jumlah + t.jumlah);
    final saldo = pemasukan - pengeluaran;

    // Total pengeluaran per kategori
    final perKategori = <String, int>{};
    for (final t in bulanIni.where((t) => !t.isPemasukan)) {
      perKategori[t.kategori] = (perKategori[t.kategori] ?? 0) + t.jumlah;
    }
    final urutan = perKategori.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Ringkasan bulanan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _geserBulan(-1),
              ),
              Text(
                DateFormat('MMMM yyyy', 'id_ID').format(_bulan),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: 'Bulan berikutnya',
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _geserBulan(1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saldo bulan ini'),
                  Text(
                    formatRupiah(saldo),
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Masuk: ${formatRupiah(pemasukan)}',
                          style: const TextStyle(color: Colors.green)),
                      Text('Keluar: ${formatRupiah(pengeluaran)}',
                          style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Pengeluaran per kategori',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (urutan.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Belum ada pengeluaran bulan ini.')),
            )
          else
            ...urutan.map((e) {
              final persen = pengeluaran == 0 ? 0.0 : e.value / pengeluaran;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key),
                        Text(formatRupiah(e.value)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: persen,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}