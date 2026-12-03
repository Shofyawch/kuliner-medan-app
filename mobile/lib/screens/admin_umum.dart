import 'package:flutter/material.dart';

import '../api.dart';
import '../tema.dart';
import 'login_screen.dart';

/// Menampilkan galat. Kalau token kedaluwarsa, kembali ke halaman login.
void galatAdmin(BuildContext context, Object e) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
  if (e is ApiException && e.status == 401) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }
}

void infoAdmin(BuildContext context, String teks) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
}

Future<bool> yakinHapus(BuildContext context, String pesan) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Konfirmasi hapus'),
      content: Text(pesan),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return ya == true;
}

/// Daftar berhalaman yang dipakai semua tab admin.
class DaftarHalaman extends StatefulWidget {
  final String path;
  final Map<String, String> query;
  final int perHalaman;
  final String satuan;
  final Widget Function(Map<String, dynamic> item, VoidCallback muatUlang) kartu;

  const DaftarHalaman({
    super.key,
    required this.path,
    required this.kartu,
    required this.satuan,
    this.query = const {},
    this.perHalaman = 15,
  });

  @override
  State<DaftarHalaman> createState() => _DaftarHalamanState();
}

class _DaftarHalamanState extends State<DaftarHalaman> {
  List<Map<String, dynamic>> _data = [];
  int _page = 1;
  int _totalPages = 1;
  int _total = 0;
  bool _loading = true;
  String? _error;
  int _urutan = 0;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    if (!mounted) return;
    final urutan = ++_urutan;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final body = await Api.instance.panggil(
        'GET',
        widget.path,
        query: {
          ...widget.query,
          'page': '$_page',
          'per_page': '${widget.perHalaman}',
        },
      );
      if (!mounted || urutan != _urutan) return;
      final meta = (body['meta'] as Map?) ?? {};
      _data = (body['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _totalPages = (meta['total_pages'] as num?)?.toInt() ?? 1;
      _total = (meta['total'] as num?)?.toInt() ?? _data.length;
      // Halaman terakhir jadi kosong setelah menghapus: mundur satu.
      if (_data.isEmpty && _page > 1) {
        _page--;
        await _muat();
        return;
      }
    } catch (e) {
      if (!mounted || urutan != _urutan) return;
      _error = '$e';
      if (e is ApiException && e.status == 401) galatAdmin(context, e);
    }
    if (mounted) setState(() => _loading = false);
  }

  void _pindah(int ke) {
    _page = ke;
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _muat, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
        children: [
          Text(
            '$_total ${widget.satuan}',
            style: const TextStyle(color: WarnaKuliner.abu),
          ),
          for (final item in _data) widget.kartu(item, _muat),
          if (_data.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Belum ada data.')),
            ),
          if (_totalPages > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _page > 1 ? () => _pindah(_page - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('Halaman $_page dari $_totalPages'),
                IconButton(
                  onPressed:
                      _page < _totalPages ? () => _pindah(_page + 1) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
