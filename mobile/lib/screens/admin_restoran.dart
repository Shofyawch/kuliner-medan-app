import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import '../tema.dart';
import 'admin_umum.dart';

class TabRestoran extends StatefulWidget {
  final VoidCallback berubah;
  const TabRestoran({super.key, required this.berubah});
  @override
  State<TabRestoran> createState() => _TabRestoranState();
}

class _TabRestoranState extends State<TabRestoran> {
  final _cari = TextEditingController();
  String _q = '';
  int _versiDaftar = 0;

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _segarkan() {
    if (!mounted) return;
    setState(() => _versiDaftar++);
    widget.berubah();
  }

  Future<void> _bukaForm([String? slug]) async {
    Map<String, dynamic>? lama;
    try {
      if (slug != null) {
        final body = await Api.instance.panggil('GET', '/restoran/$slug');
        lama = Map<String, dynamic>.from(body['data'] as Map);
      }
    } catch (e) {
      if (mounted) galatAdmin(context, e);
      return;
    }
    if (!mounted) return;
    final tersimpan = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => FormRestoran(lama: lama)),
    );
    if (tersimpan == true) _segarkan();
  }

  Future<void> _hapus(Map<String, dynamic> r) async {
    if (!await yakinHapus(
      context,
      'Hapus "${r['nama']}" beserta semua menu dan ulasannya?',
    )) {
      return;
    }
    try {
      await Api.instance.panggil('DELETE', '/restoran/${r['id']}');
      if (!mounted) return;
      infoAdmin(context, 'Restoran dihapus.');
      _segarkan();
    } catch (e) {
      if (mounted) galatAdmin(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tambah-restoran',
        onPressed: () => _bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah restoran'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: TextField(
              controller: _cari,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Cari nama restoran',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onSubmitted: (v) => setState(() => _q = v.trim()),
            ),
          ),
          Expanded(
            child: DaftarHalaman(
              key: ValueKey('$_q-$_versiDaftar'),
              path: '/restoran',
              query: {'q': _q},
              satuan: 'restoran',
              kartu: (r, _) => Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${r['nama']}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${r['kategori']} · ${r['kecamatan']}',
                        style: const TextStyle(color: WarnaKuliner.abu),
                      ),
                      Wrap(
                        spacing: 4,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.restaurant_menu),
                            label: const Text('Menu'),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => MenuAdminScreen(
                                  id: r['id'] as int,
                                  slug: '${r['slug']}',
                                  nama: '${r['nama']}',
                                ),
                              ),
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.edit),
                            label: const Text('Ubah'),
                            onPressed: () => _bukaForm('${r['slug']}'),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.delete),
                            label: const Text('Hapus'),
                            style: TextButton.styleFrom(
                              foregroundColor: WarnaKuliner.merahTeks,
                            ),
                            onPressed: () => _hapus(r),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _isian(
  TextEditingController c,
  String label, {
  bool wajib = false,
  TextInputType? tipe,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: c,
      keyboardType: tipe,
      decoration: InputDecoration(labelText: label),
      validator: wajib
          ? (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null
          : null,
    ),
  );
}

class FormRestoran extends StatefulWidget {
  final Map<String, dynamic>? lama;
  const FormRestoran({super.key, this.lama});
  @override
  State<FormRestoran> createState() => _FormRestoranState();
}

class _FormRestoranState extends State<FormRestoran> {
  final _kunci = GlobalKey<FormState>();
  final Map<String, TextEditingController> _c = {};
  String _halal = 'Status halal belum dicek';
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final d = widget.lama ?? {};
    final lokasi = (d['lokasi'] as Map?) ?? {};
    final harga = (d['harga'] as Map?) ?? {};
    final awal = <String, dynamic>{
      'nama': d['nama'],
      'alamat': d['alamat'],
      'kecamatan': d['kecamatan'],
      'kategori_khas': d['kategori'],
      'jenis_masakan': d['jenis_masakan'],
      'no_telepon': d['no_telepon'],
      'latitude': lokasi['lat'],
      'longitude': lokasi['lng'],
      'harga_min': harga['min'],
      'harga_max': harga['max'],
      // Sengaja kosong: foto lama tidak ikut ditimpa.
      'link_foto': null,
      'link_maps': d['link_maps'],
      'deskripsi': d['deskripsi'],
    };
    awal.forEach((k, v) {
      _c[k] = TextEditingController(text: v?.toString() ?? '');
    });
    _halal = d['info_halal']?.toString() ?? _halal;
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _teks(String k) => _c[k]!.text.trim();

  Future<void> _simpan() async {
    if (!_kunci.currentState!.validate()) return;
    final body = <String, dynamic>{
      for (final k in [
        'nama',
        'alamat',
        'kecamatan',
        'kategori_khas',
        'jenis_masakan',
        'no_telepon',
        'link_maps',
        'deskripsi',
      ])
        k: _teks(k),
      'latitude': double.tryParse(_teks('latitude')),
      'longitude': double.tryParse(_teks('longitude')),
      'harga_min': int.tryParse(_teks('harga_min')),
      'harga_max': int.tryParse(_teks('harga_max')),
      'info_halal': _halal,
      if (_teks('link_foto').isNotEmpty) 'link_foto': _teks('link_foto'),
    };
    setState(() => _menyimpan = true);
    try {
      final lama = widget.lama;
      if (lama == null) {
        await Api.instance.panggil('POST', '/restoran', data: body);
      } else {
        body['versi'] = lama['versi'];
        await Api.instance.panggil('PUT', '/restoran/${lama['id']}', data: body);
      }
      if (!mounted) return;
      infoAdmin(context, 'Restoran tersimpan.');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      galatAdmin(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    const angka = TextInputType.numberWithOptions(decimal: true, signed: true);
    final pilihanHalal = <String>{
      'Status halal belum dicek',
      'Halal (menurut ulasan)',
      'Non-halal (menurut ulasan)',
      _halal,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lama == null ? 'Tambah restoran' : 'Ubah restoran'),
      ),
      body: Form(
        key: _kunci,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _isian(_c['nama']!, 'Nama', wajib: true),
              _isian(_c['alamat']!, 'Alamat', wajib: true),
              _isian(_c['kecamatan']!, 'Kecamatan', wajib: true),
              _isian(_c['kategori_khas']!, 'Kategori khas', wajib: true),
              _isian(_c['jenis_masakan']!, 'Jenis masakan', wajib: true),
              _isian(_c['no_telepon']!, 'No. telepon'),
              _isian(_c['latitude']!, 'Latitude', wajib: true, tipe: angka),
              _isian(_c['longitude']!, 'Longitude', wajib: true, tipe: angka),
              _isian(_c['harga_min']!, 'Harga minimum (Rp)',
                  tipe: TextInputType.number),
              _isian(_c['harga_max']!, 'Harga maksimum (Rp)',
                  tipe: TextInputType.number),
              DropdownButtonFormField<String>(
                initialValue: _halal,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Status halal'),
                items: [
                  for (final p in pilihanHalal)
                    DropdownMenuItem(value: p, child: Text(p)),
                ],
                onChanged: (v) => _halal = v ?? _halal,
              ),
              const SizedBox(height: 12),
              _isian(
                _c['link_foto']!,
                widget.lama == null
                    ? 'Path foto (img/restoran/nama.jpg)'
                    : 'Path foto baru (kosongkan jika tetap)',
              ),
              _isian(_c['link_maps']!, 'Link Google Maps'),
              _isian(_c['deskripsi']!, 'Deskripsi'),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _menyimpan ? null : _simpan,
                  child: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuAdminScreen extends StatefulWidget {
  final int id;
  final String slug;
  final String nama;
  const MenuAdminScreen({
    super.key,
    required this.id,
    required this.slug,
    required this.nama,
  });
  @override
  State<MenuAdminScreen> createState() => _MenuAdminScreenState();
}

class _MenuAdminScreenState extends State<MenuAdminScreen> {
  List<Map<String, dynamic>>? _menu;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final body = await Api.instance.panggil('GET', '/restoran/${widget.slug}');
      if (!mounted) return;
      setState(() {
        _menu = ((body['data']['menu'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _menu = []);
      galatAdmin(context, e);
    }
  }

  Future<void> _form([Map<String, dynamic>? lama]) async {
    final kunci = GlobalKey<FormState>();
    final nama = TextEditingController(text: lama?['nama']?.toString() ?? '');
    final harga = TextEditingController(text: lama?['harga']?.toString() ?? '');
    final kategori =
        TextEditingController(text: lama?['kategori']?.toString() ?? '');
    final deskripsi =
        TextEditingController(text: lama?['deskripsi']?.toString() ?? '');

    final body = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(lama == null ? 'Tambah menu' : 'Ubah menu'),
        content: Form(
          key: kunci,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 4),
                _isian(nama, 'Nama menu', wajib: true),
                _isian(harga, 'Harga (Rp)',
                    wajib: true, tipe: TextInputType.number),
                _isian(kategori, 'Kategori (Makanan / Minuman)', wajib: true),
                _isian(deskripsi, 'Deskripsi'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (!kunci.currentState!.validate()) return;
              Navigator.pop(c, <String, dynamic>{
                'nama_menu': nama.text.trim(),
                'harga': int.tryParse(harga.text.trim()),
                'kategori': kategori.text.trim(),
                'deskripsi': deskripsi.text.trim(),
              });
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (body == null) return;

    try {
      if (lama == null) {
        await Api.instance
            .panggil('POST', '/restoran/${widget.id}/menu', data: body);
      } else {
        body['versi'] = lama['versi'];
        await Api.instance.panggil('PUT', '/menu/${lama['id']}', data: body);
      }
      if (mounted) infoAdmin(context, 'Menu tersimpan.');
    } catch (e) {
      if (mounted) galatAdmin(context, e);
    }
    if (mounted) await _muat();
  }

  Future<void> _hapus(Map<String, dynamic> m) async {
    if (!await yakinHapus(context, 'Hapus menu "${m['nama']}"?')) return;
    try {
      await Api.instance.panggil('DELETE', '/menu/${m['id']}');
      if (mounted) infoAdmin(context, 'Menu dihapus.');
    } catch (e) {
      if (mounted) galatAdmin(context, e);
    }
    if (mounted) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    final menu = _menu;
    return Scaffold(
      appBar: AppBar(title: Text('Menu ${widget.nama}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah menu'),
      ),
      body: menu == null
          ? const Center(child: CircularProgressIndicator())
          : menu.isEmpty
              ? const Center(child: Text('Belum ada menu.'))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
                  children: [
                    for (final m in menu)
                      Card(
                        child: ListTile(
                          title: Text('${m['nama']}'),
                          subtitle: Text(
                            '${rupiah((m['harga'] as num).toInt())} · ${m['kategori']}',
                          ),
                          onTap: () => _form(m),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete,
                                color: WarnaKuliner.merahTeks),
                            onPressed: () => _hapus(m),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
