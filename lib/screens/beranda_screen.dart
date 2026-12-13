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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const FormTransaksiScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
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
        child: Text('Belum ada transaksi.\nKetuk + untuk mencatat.',
            textAlign: TextAlign.center),
      );
    }

    // 4. Ada data
    return Column(
      children: [
        _kartuSaldo(provider),
        Expanded(
          child: ListView.builder(
            itemCount: provider.daftar.length,
            itemBuilder: (context, index) {
              final t = provider.daftar[index];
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
                      builder: (_) =>
                          DetailTransaksiScreen(transaksiId: t.id!),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _kartuSaldo(TransaksiProvider provider) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total saldo'),
            Text(
              formatRupiah(provider.saldo),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Masuk: ${formatRupiah(provider.totalPemasukan)}',
                    style: const TextStyle(color: Colors.green)),
                Text('Keluar: ${formatRupiah(provider.totalPengeluaran)}',
                    style: const TextStyle(color: Colors.red)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}