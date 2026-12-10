import 'package:flutter/material.dart';

// JS 7 - Aktivitas 2: Penghitung wadah dengan setState()
// Dijalankan terpisah: flutter run -t lib/counter_wadah.dart
void main() => runApp(const MaterialApp(home: CounterWadah()));

class CounterWadah extends StatefulWidget {
  const CounterWadah({super.key});

  @override
  State<CounterWadah> createState() => _CounterWadahState();
}

class _CounterWadahState extends State<CounterWadah> {
  int _diperiksa = 0;
  int _positif = 0;

  double get _persen => _diperiksa == 0 ? 0 : _positif / _diperiksa * 100;

  void _wadahAman() {
    setState(() {
      _diperiksa++;
    });
  }

  void _wadahPositif() {
    // Eksperimen Tabel 2.1: hapus setState di sini, lalu hot restart
    setState(() {
      _diperiksa++;
      _positif++;
    });
  }

  // Tombol Kurangi: hanya jika _diperiksa > 0.
  // Jaga agar _positif tidak melebihi _diperiksa.
  void _kurangi() {
    if (_diperiksa > 0) {
      setState(() {
        _diperiksa--;
        if (_positif > _diperiksa) _positif = _diperiksa;
      });
    }
  }

  void _reset() {
    setState(() {
      _diperiksa = 0;
      _positif = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hitung Wadah Penampungan')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Diperiksa : $_diperiksa',
                style: const TextStyle(fontSize: 24)),
            Text('Positif   : $_positif',
                style: const TextStyle(fontSize: 24)),
            // Merah jika >= 20%, hijau jika kurang
            Text(
              'Persentase: ${_persen.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 24,
                color: _persen >= 20 ? Colors.red : Colors.green,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                    onPressed: _wadahAman, child: const Text('Wadah Aman')),
                ElevatedButton(
                    onPressed: _wadahPositif,
                    child: const Text('Wadah Positif')),
                ElevatedButton(
                    onPressed: _kurangi, child: const Text('Kurangi')),
                OutlinedButton(onPressed: _reset, child: const Text('Reset')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}