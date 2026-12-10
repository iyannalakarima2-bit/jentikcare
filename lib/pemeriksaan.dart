import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================
// MODEL (JS 8 - Aktivitas 3)
// Field `kader` ditambahkan (opsional) agar isian "Nama Kader"
// dari JS 6 ikut tersimpan. Data lama tanpa kader tetap terbaca.
// ============================================================
class Pemeriksaan {
  const Pemeriksaan({
    required this.id,
    required this.pemilik,
    required this.alamat,
    required this.jumlahWadah,
    required this.positif,
    this.kader = '',
  });

  final String id;
  final String pemilik;
  final String alamat;
  final int jumlahWadah;
  final bool positif;
  final String kader;

  Map<String, dynamic> toMap() => {
        'id': id,
        'pemilik': pemilik,
        'alamat': alamat,
        'jumlahWadah': jumlahWadah,
        'positif': positif,
        'kader': kader,
      };

  factory Pemeriksaan.fromMap(Map<String, dynamic> m) => Pemeriksaan(
        id: m['id'] as String,
        pemilik: m['pemilik'] as String,
        alamat: m['alamat'] as String,
        jumlahWadah: m['jumlahWadah'] as int,
        positif: m['positif'] as bool,
        kader: (m['kader'] as String?) ?? '',
      );
}

// ============================================================
// REPOSITORY: satu-satunya tempat yang menyentuh SharedPreferences
// ============================================================
class PemeriksaanRepository {
  static const _key = 'data_pemeriksaan';

  // READ
  Future<List<Pemeriksaan>> semua() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Pemeriksaan.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _tulis(List<Pemeriksaan> data) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(data.map((e) => e.toMap()).toList());
    await prefs.setString(_key, json);
  }

  // CREATE
  Future<void> tambah(Pemeriksaan p) async {
    final data = await semua();
    data.add(p);
    await _tulis(data);
  }

  // UPDATE
  Future<void> ubah(Pemeriksaan p) async {
    final data = await semua();
    final i = data.indexWhere((e) => e.id == p.id);
    if (i == -1) return;
    data[i] = p;
    await _tulis(data);
  }

  // DELETE
  Future<void> hapus(String id) async {
    final data = await semua();
    data.removeWhere((e) => e.id == id);
    await _tulis(data);
  }
}