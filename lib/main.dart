import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pemeriksaan.dart';
import 'pengaturan.dart';

// ============================================================
// MAIN (JS 8): tema dibaca dari Shared Preferences sebelum runApp
// ============================================================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(JentikApp(gelapAwal: prefs.getBool(kKeyGelap) ?? false));
}

class JentikApp extends StatefulWidget {
  const JentikApp({super.key, required this.gelapAwal});

  final bool gelapAwal;

  @override
  State<JentikApp> createState() => _JentikAppState();
}

class _JentikAppState extends State<JentikApp> {
  late bool _gelap = widget.gelapAwal;

  Future<void> _ubahTema(bool nilai) async {
    setState(() => _gelap = nilai);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kKeyGelap, nilai);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JentikCare Local',
      debugShowCheckedModeBanner: false,
      themeMode: _gelap ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/dashboard': (context) => const DaftarPage(),
        '/form': (context) => const FormPage(),
        '/pengaturan': (context) => PengaturanPage(
              gelap: _gelap,
              onGelapChanged: _ubahTema,
            ),
      },
    );
  }
}

// ============================================================
// LOGIN (JS 5) - nama kader terisi otomatis dari pengaturan
// ============================================================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _namaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _muatNama();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatNama() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _namaCtrl.text = prefs.getString(kKeyNama) ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bug_report, size: 72, color: Colors.green),
                const SizedBox(height: 12),
                Text(
                  'JentikCare',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _namaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kader',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/dashboard'),
                    child: const Text('Masuk'),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Versi 1.0',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// KARTU RINGKASAN (JS 5)
// ============================================================
class RingkasanCard extends StatelessWidget {
  const RingkasanCard({
    super.key,
    required this.label,
    required this.nilai,
    required this.warna,
  });

  final String label;
  final String nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: warna,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Text(
              nilai,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DAFTAR PEMERIKSAAN (JS 8 - Aktivitas 3)
// Menggantikan PemeriksaanPage JS 7. Data dimuat dari repository,
// sehingga tidak hilang saat aplikasi ditutup.
// CRUD: tambah (+), ubah (ketuk item), hapus (ikon sampah + dialog).
// Filter dan ringkasan dari JS 7 dipertahankan.
// ============================================================
class DaftarPage extends StatefulWidget {
  const DaftarPage({super.key});

  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  final _repo = PemeriksaanRepository();
  List<Pemeriksaan> _data = [];
  bool _memuat = true;
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  List<Pemeriksaan> get _tampil {
    if (_filter == 'Positif') return _data.where((p) => p.positif).toList();
    if (_filter == 'Aman') return _data.where((p) => !p.positif).toList();
    return _data;
  }

  Future<void> _muat() async {
    final data = await _repo.semua();
    if (!mounted) return;
    setState(() {
      _data = data;
      _memuat = false;
    });
  }

  Future<void> _tambah() async {
    final hasil = await Navigator.pushNamed(context, '/form');
    if (hasil is! Map<String, dynamic>) return;
    await _repo.tambah(Pemeriksaan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      pemilik: hasil['pemilik'] as String,
      alamat: hasil['alamat'] as String,
      jumlahWadah: hasil['jumlah'] as int,
      positif: hasil['positif'] as bool,
      kader: (hasil['kader'] as String?) ?? '',
    ));
    await _muat();
  }

  Future<void> _ubah(Pemeriksaan p) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormPage(awal: p)),
    );
    if (hasil is! Map<String, dynamic>) return;
    await _repo.ubah(Pemeriksaan(
      id: p.id, // id tetap sama
      pemilik: hasil['pemilik'] as String,
      alamat: hasil['alamat'] as String,
      jumlahWadah: hasil['jumlah'] as int,
      positif: hasil['positif'] as bool,
      kader: (hasil['kader'] as String?) ?? '',
    ));
    await _muat();
  }

  Future<void> _konfirmasiHapus(Pemeriksaan p) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus data?'),
        content: Text('Data ${p.pemilik} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    await _repo.hapus(p.id);
    await _muat();
  }

  @override
  Widget build(BuildContext context) {
    final total = _data.length;
    final positif = _data.where((p) => p.positif).length;
    final persen = total == 0 ? 0.0 : positif / total * 100;
    final daftar = _tampil;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Pemeriksaan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Pengaturan',
            onPressed: () => Navigator.pushNamed(context, '/pengaturan'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambah,
        child: const Icon(Icons.add),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: RingkasanCard(
                          label: 'Total',
                          nilai: '$total',
                          warna: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RingkasanCard(
                          label: 'Positif',
                          nilai: '$positif',
                          warna: Colors.red,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RingkasanCard(
                          label: 'Persentase',
                          nilai: '${persen.toStringAsFixed(1)}%',
                          warna: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Semua', 'Aman', 'Positif']
                        .map((f) => ChoiceChip(
                              label: Text(f),
                              selected: _filter == f,
                              onSelected: (_) => setState(() => _filter = f),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: daftar.isEmpty
                        ? const Center(child: Text('Belum ada data. Ketuk +'))
                        : ListView.builder(
                            itemCount: daftar.length,
                            itemBuilder: (context, i) {
                              final p = daftar[i];
                              return Card(
                                child: ListTile(
                                  leading: Icon(
                                    p.positif
                                        ? Icons.warning
                                        : Icons.check_circle,
                                    color:
                                        p.positif ? Colors.red : Colors.green,
                                  ),
                                  title: Text(p.pemilik),
                                  subtitle: Text(
                                    '${p.alamat} - ${p.jumlahWadah} wadah',
                                  ),
                                  onTap: () => _ubah(p),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _konfirmasiHapus(p),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ============================================================
// FORM + VALIDASI (JS 6), mode tambah/ubah (JS 8)
// awal == null -> tambah, awal terisi -> ubah
// ============================================================
class FormPage extends StatefulWidget {
  const FormPage({super.key, this.awal});

  final Pemeriksaan? awal;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _kaderCtrl = TextEditingController();
  final _pemilikCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _jumlahCtrl = TextEditingController();
  bool _positif = false;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    if (a != null) {
      _kaderCtrl.text = a.kader;
      _pemilikCtrl.text = a.pemilik;
      _alamatCtrl.text = a.alamat;
      _jumlahCtrl.text = a.jumlahWadah.toString();
      _positif = a.positif;
    } else {
      _isiKaderDariPengaturan();
    }
  }

  // Mode tambah: nama kader diisi dari pengaturan (jika ada)
  Future<void> _isiKaderDariPengaturan() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    if (_kaderCtrl.text.isEmpty) {
      _kaderCtrl.text = prefs.getString(kKeyNama) ?? '';
    }
  }

  @override
  void dispose() {
    _kaderCtrl.dispose();
    _pemilikCtrl.dispose();
    _alamatCtrl.dispose();
    _jumlahCtrl.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    final hasil = <String, dynamic>{
      'kader': _kaderCtrl.text.trim(),
      'pemilik': _pemilikCtrl.text.trim(),
      'alamat': _alamatCtrl.text.trim(),
      'jumlah': int.parse(_jumlahCtrl.text.trim()),
      'positif': _positif,
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Data ${hasil['pemilik']} berhasil disimpan')),
    );
    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    final ubah = widget.awal != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(ubah ? 'Ubah Pemeriksaan' : 'Form Pemeriksaan'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _kaderCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Kader',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama kader wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pemilikCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Pemilik Rumah',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama pemilik wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _alamatCtrl,
              decoration: const InputDecoration(
                labelText: 'Alamat (RT/RW)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Alamat minimal 5 karakter'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _jumlahCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Tempat Penampungan Air',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final angka = int.tryParse((v ?? '').trim());
                if (angka == null) return 'Jumlah harus berupa angka';
                if (angka < 0) return 'Jumlah tidak boleh negatif';
                return null;
              },
            ),
            SwitchListTile(
              title: const Text('Ditemukan jentik nyamuk'),
              value: _positif,
              onChanged: (v) => setState(() => _positif = v),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _simpan,
              child: Text(ubah ? 'Simpan Perubahan' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}