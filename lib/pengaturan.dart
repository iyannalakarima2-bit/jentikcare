import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================
// HALAMAN PENGATURAN (JS 8 - Aktivitas 2)
// Nama kader, wilayah tugas (pengaturan ke-3), tema gelap,
// dan tombol Hapus Pengaturan.
// ============================================================
const kKeyNama = 'nama_kader';
const kKeyGelap = 'tema_gelap';
const kKeyWilayah = 'wilayah_tugas';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({
    super.key,
    required this.gelap,
    required this.onGelapChanged,
  });

  final bool gelap;
  final ValueChanged<bool> onGelapChanged;

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final _namaCtrl = TextEditingController();
  final _wilayahCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _wilayahCtrl.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    final prefs = await SharedPreferences.getInstance();
    _namaCtrl.text = prefs.getString(kKeyNama) ?? '';
    _wilayahCtrl.text = prefs.getString(kKeyWilayah) ?? '';
  }

  void _info(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _simpanNama() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kKeyNama, _namaCtrl.text.trim());
    if (!mounted) return;
    _info('Nama kader tersimpan');
  }

  Future<void> _simpanWilayah() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kKeyWilayah, _wilayahCtrl.text.trim());
    if (!mounted) return;
    _info('Wilayah tugas tersimpan');
  }

  Future<void> _hapusPengaturan() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(kKeyNama);
    await prefs.remove(kKeyWilayah);
    if (!mounted) return;
    _namaCtrl.clear();
    _wilayahCtrl.clear();
    _info('Pengaturan nama dan wilayah dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _namaCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Kader',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _simpanNama,
            child: const Text('Simpan Nama'),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _wilayahCtrl,
            decoration: const InputDecoration(
              labelText: 'Wilayah Tugas',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _simpanWilayah,
            child: const Text('Simpan Wilayah'),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('Tema gelap'),
            value: widget.gelap,
            onChanged: widget.onGelapChanged,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _hapusPengaturan,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Hapus Pengaturan'),
          ),
        ],
      ),
    );
  }
}