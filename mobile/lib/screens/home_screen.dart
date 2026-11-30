import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import 'detail_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _cari = TextEditingController();
  final _scroll = ScrollController();

  List<Kategori> _kategori = [];
  String _kategoriDipilih = '';
  final List<Restoran> _data = [];
  int _page = 1;
  int _totalPages = 1;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatKategori();
    _muatUlang();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        _muatBerikutnya();
      }
    });
  }

  Future<void> _muatKategori() async {
    try {
      final k = await Api.instance.kategori();
      if (mounted) setState(() => _kategori = k);
    } catch (_) {
      /* daftar kategori opsional */
    }
  }

  Future<void> _muatUlang() async {
    _data.clear();
    _page = 1;
    _totalPages = 1;
    await _muat();
  }

  Future<void> _muatBerikutnya() async {
    if (_loading || _page >= _totalPages) return;
    _page++;
    await _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final (list, total) = await Api.instance.restoran(
        q: _cari.text.trim(),
        kategori: _kategoriDipilih,
        page: _page,
      );
      _data.addAll(list);
      _totalPages = total;
    } on ApiException catch (e) {
      if (e.status == 401) {
        _keLogin();
        return;
      }
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _keLogin() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuliner Medan'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Api.instance.logout();
              _keLogin();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _cari,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari restoran...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _cari.clear();
                    _muatUlang();
                  },
                ),
              ),
              onSubmitted: (_) => _muatUlang(),
            ),
          ),
          if (_kategori.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  _chip('Semua', ''),
                  for (final k in _kategori)
                    _chip('${k.nama} (${k.jumlah})', k.nama),
                ],
              ),
            ),
          Expanded(child: _isi()),
        ],
      ),
    );
  }

  Widget _chip(String label, String nilai) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: ChoiceChip(
      label: Text(label),
      selected: _kategoriDipilih == nilai,
      onSelected: (_) {
        setState(() => _kategoriDipilih = nilai);
        _muatUlang();
      },
    ),
  );

  Widget _isi() {
    if (_error != null && _data.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _muatUlang,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_data.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_data.isEmpty) {
      return const Center(child: Text('Restoran tidak ditemukan.'));
    }
    return RefreshIndicator(
      onRefresh: _muatUlang,
      child: ListView.builder(
        controller: _scroll,
        itemCount: _data.length + (_page < _totalPages ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= _data.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final r = _data[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: _foto(r.foto),
              title: Text(r.nama, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                '${r.kategori} · ${r.kecamatan}\n${r.hargaLabel}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              isThreeLine: true,
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  Text(r.rating.toStringAsFixed(1)),
                ],
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetailScreen(slug: r.slug, nama: r.nama),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _foto(String? url) {
    const kosong = SizedBox(
      width: 56,
      height: 56,
      child: Icon(Icons.restaurant, size: 32),
    );
    if (url == null || url.isEmpty) return kosong;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => kosong,
      ),
    );
  }
}
