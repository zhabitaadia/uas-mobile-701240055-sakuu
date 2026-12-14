import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers.dart';
import '../providers/transaksi_provider.dart';
import 'detail_transaksi_screen.dart';
import 'form_transaksi_screen.dart';
import 'ringkasan_screen.dart';
import 'semua_transaksi_screen.dart';

const _hijau = Color(0xFF1F6B3A);
const _hijauMuda = Color(0xFF2C7E4A);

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

  void _buka(Widget halaman) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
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

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(),
            _kartuSaldo(provider),
            Expanded(child: _isi(provider)),
          ],
        ),
      ),
      bottomNavigationBar: _menuBawah(),
    );
  }

  // Sapaan dan judul
  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, Zhabita',
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
              Text(
                'Sakuu',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Spacer(),
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              tooltip: 'Semua transaksi',
              icon: const Icon(Icons.list_alt),
              onPressed: () => _buka(const SemuaTransaksiScreen()),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu saldo hijau
  Widget _kartuSaldo(TransaksiProvider provider) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _hijau,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total saldo', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 4),
          Text(
            formatRupiah(provider.saldo),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _kotakInfo(
                  Icons.arrow_downward,
                  'Masuk',
                  formatRupiah(provider.totalPemasukan),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _kotakInfo(
                  Icons.arrow_upward,
                  'Keluar',
                  formatRupiah(provider.totalPengeluaran),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kotakInfo(IconData ikon, String label, String nilai) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _hijauMuda,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(ikon, size: 20, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  nilai,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Isi: memuat, galat, kosong, atau daftar
  Widget _isi(TransaksiProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(provider.error!),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(140, 44),
              ),
              onPressed: () => provider.muatTransaksi(),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (provider.daftar.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Belum ada transaksi.\nKetuk + untuk mulai mencatat.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final terbaru = provider.daftar.take(10).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
          child: Row(
            children: [
              const Text(
                'Terbaru',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _buka(const SemuaTransaksiScreen()),
                child: const Text('Lihat semua'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: ListView.separated(
              itemCount: terbaru.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 72, endIndent: 16),
              itemBuilder: (context, index) {
                final t = terbaru[index];
                return ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: CircleAvatar(
                    backgroundColor: t.isPemasukan
                        ? const Color(0xFFE3F3E8)
                        : const Color(0xFFFDE8E6),
                    child: Icon(
                      _ikonKategori(t.kategori),
                      color: t.isPemasukan
                          ? _hijau
                          : const Color(0xFFC0392B),
                    ),
                  ),
                  title: Text(t.judul),
                  subtitle:
                      Text('${t.kategori} • ${formatTanggal(t.tanggal)}'),
                  trailing: Text(
                    '${t.isPemasukan ? '+' : '-'}${formatRupiah(t.jumlah)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: t.isPemasukan
                          ? _hijau
                          : const Color(0xFFC0392B),
                    ),
                  ),
                  onTap: () =>
                      _buka(DetailTransaksiScreen(transaksiId: t.id!)),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // Menu bawah: Beranda, tombol + di tengah, Ringkasan
  Widget _menuBawah() {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _itemMenu(Icons.home, 'Beranda', true, () {}),
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _buka(const FormTransaksiScreen()),
              child: Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: _hijau,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 28),
              ),
            ),
            _itemMenu(
              Icons.bar_chart,
              'Ringkasan',
              false,
              () => _buka(const RingkasanScreen()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemMenu(
    IconData ikon,
    String label,
    bool aktif,
    VoidCallback onTap,
  ) {
    final warna = aktif ? _hijau : Colors.black45;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, color: warna),
            Text(label, style: TextStyle(fontSize: 11, color: warna)),
          ],
        ),
      ),
    );
  }
}