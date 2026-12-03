import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import '../tema.dart';
import 'admin_screen.dart';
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
  int _totalRestoran = 0;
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
      if (_page == 1) _totalRestoran = list.isEmpty ? 0 : _data.length + (total - 1) * 10;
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
        title: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            children: [
              TextSpan(text: 'Kuliner ', style: TextStyle(color: WarnaKuliner.putih)),
              TextSpan(text: 'Medan', style: TextStyle(color: WarnaKuliner.emasTerang)),
            ],
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: ColoredBox(color: WarnaKuliner.emas, child: SizedBox(height: 2, width: double.infinity)),
        ),
        actions: [
          if (Api.instance.role == 'admin')
            IconButton(
              tooltip: 'Dashboard admin',
              icon: const Icon(Icons.admin_panel_settings,
                  color: WarnaKuliner.emasTerang),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminScreen()),
                );
                if (mounted && Api.instance.sudahLogin) _muatUlang();
              },
            ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout, color: WarnaKuliner.emasTerang),
            onPressed: () async {
              await Api.instance.logout();
              _keLogin();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [WarnaKuliner.marun, WarnaKuliner.marunGelap],
              ),
              border: Border(
                bottom: BorderSide(color: WarnaKuliner.emas, width: 2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mau makan enak di mana hari ini?',
                  style: TextStyle(
                    color: WarnaKuliner.putih,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.restaurant, size: 13, color: WarnaKuliner.emasTerang),
                    const SizedBox(width: 5),
                    Text(
                      _kategoriDipilih.isEmpty
                          ? 'Jelajahi kuliner khas Kota Medan'
                          : 'Kategori: $_kategoriDipilih',
                      style: const TextStyle(
                        color: Color(0xFFF3E3C9),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _cari,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari Soto Medan, BPK, Lontong...',
                    hintStyle: const TextStyle(color: WarnaKuliner.abu, fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: WarnaKuliner.marun),
                    isDense: true,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear, color: WarnaKuliner.abu),
                      onPressed: () {
                        _cari.clear();
                        _muatUlang();
                      },
                    ),
                  ),
                  onSubmitted: (_) => _muatUlang(),
                ),
              ],
            ),
          ),
          if (_kategori.isNotEmpty)
            SizedBox(
              height: 54,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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

  Widget _chip(String label, String nilai) {
    final dipilih = _kategoriDipilih == nilai;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            color: dipilih ? WarnaKuliner.putih : WarnaKuliner.teks,
            fontWeight: dipilih ? FontWeight.w700 : FontWeight.w500,
            fontSize: 12.5,
          ),
        ),
        selected: dipilih,
        selectedColor: WarnaKuliner.marun,
        backgroundColor: WarnaKuliner.putih,
        checkmarkColor: WarnaKuliner.emasTerang,
        side: BorderSide(color: dipilih ? WarnaKuliner.marun : WarnaKuliner.garis),
        shape: const StadiumBorder(),
        onSelected: (_) {
          setState(() => _kategoriDipilih = nilai);
          _muatUlang();
        },
      ),
    );
  }

  Widget _isi() {
    if (_error != null && _data.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: WarnaKuliner.marun),
              const SizedBox(height: 10),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 14),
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
      return const Center(
        child: CircularProgressIndicator(color: WarnaKuliner.marun),
      );
    }
    if (_data.isEmpty) {
      return const Center(
        child: Text(
          'Restoran tidak ditemukan.',
          style: TextStyle(color: WarnaKuliner.abu),
        ),
      );
    }
    return RefreshIndicator(
      color: WarnaKuliner.marun,
      onRefresh: _muatUlang,
      child: ListView.builder(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
        itemCount: _data.length + (_page < _totalPages ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= _data.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(color: WarnaKuliner.marun),
              ),
            );
          }
          final r = _data[i];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 7),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () async {
                final berubah = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => DetailScreen(slug: r.slug, nama: r.nama),
                  ),
                );
                if (berubah == true && mounted) _muatUlang();
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      _fotoBanner(r.foto, r.nama),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: WarnaKuliner.marunGelap.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: WarnaKuliner.emas, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star, color: WarnaKuliner.emasTerang, size: 15),
                              const SizedBox(width: 4),
                              Text(
                                r.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: WarnaKuliner.putih,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: WarnaKuliner.teks,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${r.kategori} · ${r.kecamatan}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: WarnaKuliner.abu,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(child: BadgeHalal(infoHalal: r.infoHalal)),
                            const SizedBox(width: 8),
                            Text(
                              r.hargaLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: WarnaKuliner.marun,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _fotoBanner(String? url, String nama) {
    final inisial = nama.trim().isEmpty ? 'K' : nama.trim()[0].toUpperCase();
    final fallback = Container(
      height: 155,
      width: double.infinity,
      color: const Color(0xFFEADCC6),
      alignment: Alignment.center,
      child: Text(
        inisial,
        style: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w800,
          color: WarnaKuliner.marun.withValues(alpha: 0.45),
        ),
      ),
    );
    if (url == null || url.isEmpty) return fallback;
    return Image.network(
      url,
      height: 155,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
