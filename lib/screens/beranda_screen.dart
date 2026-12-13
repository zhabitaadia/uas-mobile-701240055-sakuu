import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers.dart';
import '../providers/transaksi_provider.dart';
import 'detail_transaksi_screen.dart';
import 'form_transaksi_screen.dart';
import 'ringkasan_screen.dart';
import 'semua_transaksi_screen.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  @override
  void initState() {
    super.initState();
    // Muat data dari SQLite setelah halaman pertama selesai digambar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TransaksiProvider>().muatTransaksi();
      }
    });
  }

  // Ikon sesuai kategori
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sakuu'),
        actions: [
          IconButton(
            tooltip: 'Ringkasan bulanan',
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RingkasanScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Semua transaksi',
            icon: const Icon(Icons.list_alt),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SemuaTransaksiScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: _buildBody(provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const FormTransaksiScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Catat'),
      ),
    );
  }

  Widget _buildBody(TransaksiProvider provider) {
    // 1. Keadaan memuat
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Keadaan galat
    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(provider.error!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => provider.muatTransaksi(),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    // 3. Keadaan kosong
    if (provider.daftar.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Belum ada transaksi.\nKetuk Catat untuk mulai.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // 4. Ada data
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        _kartuSaldo(provider),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Transaksi terbaru',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: provider.daftar.length,
            itemBuilder: (context, index) {
              final t = provider.daftar[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: t.isPemasukan
                        ? scheme.primaryContainer
                        : scheme.errorContainer,
                    child: Icon(
                      _ikonKategori(t.kategori),
                      color: t.isPemasukan
                          ? scheme.onPrimaryContainer
                          : scheme.onErrorContainer,
                    ),
                  ),
                  title: Text(t.judul),
                  subtitle:
                      Text('${t.kategori} • ${formatTanggal(t.tanggal)}'),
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
                        builder: (_) =>
                            DetailTransaksiScreen(transaksiId: t.id!),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _kartuSaldo(TransaksiProvider provider) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total saldo',
            style: TextStyle(color: scheme.onPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            formatRupiah(provider.saldo),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: scheme.onPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _infoKecil(
                  Icons.arrow_downward,
                  'Masuk',
                  formatRupiah(provider.totalPemasukan),
                  scheme.onPrimary,
                ),
              ),
              Expanded(
                child: _infoKecil(
                  Icons.arrow_upward,
                  'Keluar',
                  formatRupiah(provider.totalPengeluaran),
                  scheme.onPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoKecil(IconData ikon, String label, String nilai, Color warna) {
    return Row(
      children: [
        Icon(ikon, size: 18, color: warna),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: warna)),
            Text(
              nilai,
              style: TextStyle(fontWeight: FontWeight.w600, color: warna),
            ),
          ],
        ),
      ],
    );
  }
}