import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../helpers.dart';
import '../models/transaksi.dart';
import '../providers/transaksi_provider.dart';

class FormTransaksiScreen extends StatefulWidget {
  // Kalau transaksi diisi -> mode ubah. Kalau null -> mode tambah.
  final Transaksi? transaksi;

  const FormTransaksiScreen({super.key, this.transaksi});

  @override
  State<FormTransaksiScreen> createState() => _FormTransaksiScreenState();
}

class _FormTransaksiScreenState extends State<FormTransaksiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _jumlahCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  String _jenis = 'pengeluaran';
  String _kategori = kategoriPengeluaran.first;
  DateTime _tanggal = DateTime.now();

  bool get _modeUbah => widget.transaksi != null;

  List<String> get _daftarKategori =>
      _jenis == 'pemasukan' ? kategoriPemasukan : kategoriPengeluaran;

  @override
  void initState() {
    super.initState();
    final t = widget.transaksi;
    if (t != null) {
      _judulCtrl.text = t.judul;
      _jumlahCtrl.text = t.jumlah.toString();
      _catatanCtrl.text = t.catatan;
      _jenis = t.jenis;
      _kategori = t.kategori;
      _tanggal = t.tanggal;
    }
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _jumlahCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil != null) {
      setState(() => _tanggal = hasil);
    }
  }

  Future<void> _simpan() async {
    // Jalankan semua validator. Kalau ada yang gagal, berhenti.
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TransaksiProvider>();
    final data = Transaksi(
      id: widget.transaksi?.id,
      judul: _judulCtrl.text.trim(),
      jumlah: int.parse(_jumlahCtrl.text),
      jenis: _jenis,
      kategori: _kategori,
      tanggal: _tanggal,
      catatan: _catatanCtrl.text.trim(),
    );

    if (_modeUbah) {
      await provider.ubahTransaksi(data);
    } else {
      await provider.tambahTransaksi(data);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah transaksi' : 'Tambah transaksi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'pengeluaran', label: Text('Pengeluaran')),
                ButtonSegment(value: 'pemasukan', label: Text('Pemasukan')),
              ],
              selected: {_jenis},
              onSelectionChanged: (pilihan) {
                setState(() {
                  _jenis = pilihan.first;
                  _kategori = _daftarKategori.first;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _judulCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _jumlahCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Jumlah (Rp)',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Jumlah tidak boleh kosong';
                }
                final angka = int.tryParse(value);
                if (angka == null || angka <= 0) {
                  return 'Jumlah harus lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text('Kategori'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _daftarKategori.map((k) {
                return ChoiceChip(
                  label: Text(k),
                  selected: _kategori == k,
                  onSelected: (_) => setState(() => _kategori = k),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pilihTanggal,
              icon: const Icon(Icons.calendar_today),
              label: Text(formatTanggal(_tanggal)),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _catatanCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _simpan,
              child: Text(_modeUbah ? 'Simpan perubahan' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}