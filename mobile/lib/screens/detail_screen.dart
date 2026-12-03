import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../config.dart';
import '../models.dart';
import '../tema.dart';

class DetailScreen extends StatefulWidget {
  final String slug;
  final String nama;
  const DetailScreen({super.key, required this.slug, required this.nama});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Restoran? _r;
  List<Ulasan> _ulasan = [];
  String? _error;
  bool _berubah = false;

  bool get _isAdmin => Api.instance.role == 'admin';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _error = null);
    try {
      final r = await Api.instance.detail(widget.slug);
      final u = await Api.instance.ulasan(r.id);
      if (mounted) {
        setState(() {
          _r = r;
          _ulasan = u;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  void _info(String pesan, {bool sukses = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: sukses ? WarnaKuliner.hijauTeks : WarnaKuliner.marunGelap,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Ulasan? _ulasanSaya() {
    final user = Api.instance.username;
    if (user == null || user.isEmpty) return null;
    for (final u in _ulasan) {
      if (u.pengguna == user) return u;
    }
    return null;
  }

  bool _bolehKelolaUlasan(Ulasan u) {
    final user = Api.instance.username;
    return _isAdmin || (user != null && user.isNotEmpty && u.pengguna == user);
  }

  Future<void> _bukaFormUlasan({Ulasan? lama}) async {
    final r = _r;
    if (r == null) return;
    var bintang = lama?.rating ?? 5;
    final komentar = TextEditingController(text: lama?.komentar ?? '');

    final kirim = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: WarnaKuliner.krem,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (ctx, setSheet) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                lama == null ? 'Ulasan untuk ${r.nama}' : 'Ubah Ulasan',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: WarnaKuliner.marunGelap,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      icon: Icon(
                        i <= bintang ? Icons.star : Icons.star_border,
                        color: WarnaKuliner.emas,
                        size: 34,
                      ),
                      onPressed: () => setSheet(() => bintang = i),
                    ),
                ],
              ),
              TextField(
                controller: komentar,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Tulis pengalaman makanmu (opsional)',
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(lama == null ? 'Kirim Ulasan' : 'Simpan Perubahan'),
              ),
            ],
          ),
        ),
      ),
    );

    final teksKomentar = komentar.text.trim();
    Future.delayed(const Duration(milliseconds: 500), komentar.dispose);
    if (kirim != true || !mounted) return;

    try {
      if (lama == null) {
        await Api.instance.tulisUlasan(r.id, bintang, teksKomentar);
        _info('Ulasan terkirim.');
      } else {
        await Api.instance.ubahUlasan(lama.id, bintang, teksKomentar, lama.versi);
        _info('Ulasan berhasil diubah.');
      }
      _berubah = true;
      await _muat();
    } on ApiException catch (e) {
      _info(e.message, sukses: false);
      if (e.status == 409) await _muat();
    } catch (e) {
      _info(e.toString(), sukses: false);
    }
  }

  Future<void> _hapusUlasan(Ulasan u) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: WarnaKuliner.krem,
        title: const Text('Hapus Ulasan?'),
        content: Text('Yakin ingin menghapus ulasan dari ${u.pengguna}?'),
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
    if (ya != true || !mounted) return;
    try {
      await Api.instance.hapusUlasan(u.id);
      _berubah = true;
      _info('Ulasan dihapus.');
      await _muat();
    } catch (e) {
      _info(e.toString(), sukses: false);
    }
  }

  Future<void> _ubahRestoran() async {
    final r = _r;
    if (r == null) return;

    final nama = TextEditingController(text: r.nama);
    final alamat = TextEditingController(text: r.alamat);
    final kecamatan = TextEditingController(text: r.kecamatan);
    final kategori = TextEditingController(text: r.kategori);
    final masakan = TextEditingController(text: r.jenisMasakan);
    final hMin = TextEditingController(text: r.hargaMin?.toString() ?? '');
    final hMax = TextEditingController(text: r.hargaMax?.toString() ?? '');
    final telepon = TextEditingController(text: r.noTelepon ?? '');
    final deskripsi = TextEditingController(text: r.deskripsi ?? '');

    const opsiHalalDasar = [
      'Status halal belum dicek',
      'Halal (menurut ulasan)',
      'Non-halal (menurut ulasan)',
    ];
    final halalAwal = (r.infoHalal ?? '').trim();
    final opsiHalal = [
      if (halalAwal.isNotEmpty && !opsiHalalDasar.contains(halalAwal)) halalAwal,
      ...opsiHalalDasar,
    ];
    var halalDipilih = halalAwal.isEmpty ? opsiHalalDasar.first : halalAwal;

    final simpan = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: WarnaKuliner.krem,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (ctx, setSheet) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Ubah Data Restoran (v${r.versi})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: WarnaKuliner.marunGelap,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nama,
                  decoration: const InputDecoration(labelText: 'Nama Restoran'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: alamat,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Alamat'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: kecamatan,
                  decoration: const InputDecoration(labelText: 'Kecamatan'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: kategori,
                        decoration: const InputDecoration(labelText: 'Kategori Khas'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: masakan,
                        decoration: const InputDecoration(labelText: 'Jenis Masakan'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: hMin,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Harga Min (Rp)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: hMax,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Harga Max (Rp)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: halalDipilih,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Status Halal'),
                  items: [
                    for (final o in opsiHalal)
                      DropdownMenuItem(value: o, child: Text(o)),
                  ],
                  onChanged: (v) {
                    if (v != null) setSheet(() => halalDipilih = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: telepon,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'No. Telepon (opsional)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deskripsi,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Deskripsi (opsional)'),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Simpan Perubahan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    dynamic angkaAtauTeks(String s) {
      final t = s.trim();
      if (t.isEmpty) return null;
      return int.tryParse(t) ?? t;
    }

    final payload = <String, dynamic>{
      'versi': r.versi,
      'nama': nama.text.trim(),
      'alamat': alamat.text.trim(),
      'kecamatan': kecamatan.text.trim(),
      'kategori_khas': kategori.text.trim(),
      'jenis_masakan': masakan.text.trim(),
      'harga_min': angkaAtauTeks(hMin.text),
      'harga_max': angkaAtauTeks(hMax.text),
      'info_halal': halalDipilih,
      'no_telepon': telepon.text.trim(),
      'deskripsi': deskripsi.text.trim(),
    };

    Future.delayed(const Duration(milliseconds: 500), () {
      for (final c in [
        nama, alamat, kecamatan, kategori, masakan, hMin, hMax, telepon, deskripsi,
      ]) {
        c.dispose();
      }
    });

    if (simpan != true || !mounted) return;
    try {
      await Api.instance.ubahRestoran(r.id, payload);
      _berubah = true;
      _info('Data restoran berhasil diubah.');
      await _muat();
    } on ApiException catch (e) {
      _info(e.message, sukses: false);
      if (e.status == 409) await _muat();
    } catch (e) {
      _info(e.toString(), sukses: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    final ulasanSaya = _ulasanSaya();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_berubah);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(r?.nama ?? widget.nama),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(2),
            child: ColoredBox(color: WarnaKuliner.emas, child: SizedBox(height: 2, width: double.infinity)),
          ),
          actions: [
            if (_isAdmin && r != null)
              IconButton(
                tooltip: 'Ubah data restoran',
                icon: const Icon(Icons.edit_outlined, color: WarnaKuliner.emasTerang),
                onPressed: _ubahRestoran,
              ),
            if (r?.linkMaps != null && r!.linkMaps!.isNotEmpty)
              IconButton(
                tooltip: 'Buka di Google Maps',
                icon: const Icon(Icons.map_outlined, color: WarnaKuliner.emasTerang),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: r.linkMaps!));
                  _info('Link Maps disalin ke clipboard!');
                },
              ),
            IconButton(
              tooltip: 'Salin nama restoran',
              icon: const Icon(Icons.share_outlined, color: WarnaKuliner.emasTerang),
              onPressed: () {
                if (r == null) return;
                final teks = '${r.nama}\n${r.alamat}, ${r.kecamatan}\n⭐ ${r.rating.toStringAsFixed(1)} · ${r.hargaLabel}';
                Clipboard.setData(ClipboardData(text: teks));
                _info('Info restoran disalin!');
              },
            ),
          ],
        ),
        floatingActionButton: r == null
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _bukaFormUlasan(lama: ulasanSaya),
                icon: Icon(ulasanSaya == null ? Icons.rate_review : Icons.edit),
                label: Text(
                  ulasanSaya == null ? 'Tulis Ulasan' : 'Ubah Ulasanku',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
        body: _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _muat,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              )
            : r == null
            ? const Center(
                child: CircularProgressIndicator(color: WarnaKuliner.marun),
              )
            : RefreshIndicator(
                color: WarnaKuliner.marun,
                onRefresh: _muat,
                child: _isi(r),
              ),
      ),
    );
  }

  Widget _isi(Restoran r) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        if (r.foto != null && r.foto!.isNotEmpty)
          Image.network(
            r.foto!,
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.nama,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: WarnaKuliner.marunGelap,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: WarnaKuliner.kremKartu,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${r.kategori} · ${r.jenisMasakan}',
                          style: const TextStyle(
                            color: Color(0xFF735312),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      BadgeHalal(infoHalal: r.infoHalal),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      const Icon(Icons.star, color: WarnaKuliner.emas, size: 19),
                      Text(
                        '${r.rating.toStringAsFixed(1)} Google (${r.jumlahUlasan})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: WarnaKuliner.teks,
                        ),
                      ),
                      if (r.ratingWeb != null)
                        Text(
                          '· ${r.ratingWeb!.toStringAsFixed(1)} pengunjung (${r.jumlahUlasanWeb})',
                          style: const TextStyle(color: WarnaKuliner.abu),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _baris(Icons.place, '${r.alamat}, ${r.kecamatan}'),
                  _baris(Icons.payments, r.hargaLabel),
                  if (r.noTelepon != null && r.noTelepon!.isNotEmpty)
                    _baris(Icons.phone, r.noTelepon!),
                  if (r.linkMaps != null && r.linkMaps!.isNotEmpty)
                    _baris(Icons.map_outlined, 'Lihat di Google Maps (salin dari ikon 🗺️ di atas)'),
                  if (r.jarakKm != null) ...[ 
                    const SizedBox(height: 4),
                    _baris(
                      Icons.near_me,
                      '${r.jarakKm!.toStringAsFixed(1)} km dari pusat kota',
                    ),
                  ],
                  if (r.deskripsi != null && r.deskripsi!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      r.deskripsi!,
                      style: const TextStyle(color: WarnaKuliner.teks, height: 1.45),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        _judul('Daftar Menu (${r.menu.length})'),
        if (r.menu.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Belum ada menu.', style: TextStyle(color: WarnaKuliner.abu)),
          ),
        for (final m in r.menu)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: ListTile(
              dense: true,
              leading: _fotoMenu(m.nama),
              title: Text(
                m.nama,
                style: const TextStyle(fontWeight: FontWeight.w600, color: WarnaKuliner.teks),
              ),
              subtitle: m.kategori == null
                  ? null
                  : Text(m.kategori!, style: const TextStyle(color: WarnaKuliner.abu)),
              trailing: Text(
                rupiah(m.harga),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: WarnaKuliner.marun,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        _judul('Ulasan Pengunjung (${_ulasan.length})'),
        if (_ulasan.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('Belum ada ulasan.', style: TextStyle(color: WarnaKuliner.abu)),
          ),
        for (final u in _ulasan)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: WarnaKuliner.marun,
                foregroundColor: WarnaKuliner.emasTerang,
                child: Text(
                  u.pengguna.isEmpty ? '?' : u.pengguna[0].toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      u.pengguna,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  for (var i = 0; i < u.rating; i++)
                    const Icon(Icons.star, size: 15, color: WarnaKuliner.emas),
                  if (_bolehKelolaUlasan(u)) ...[
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(
                      tooltip: 'Opsi ulasan',
                      padding: EdgeInsets.zero,
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(28, 28),
                      ),
                      color: WarnaKuliner.putih,
                      icon: const Icon(Icons.more_vert, size: 20, color: WarnaKuliner.abu),
                      onSelected: (aksi) {
                        if (aksi == 'edit') {
                          _bukaFormUlasan(lama: u);
                        } else if (aksi == 'hapus') {
                          _hapusUlasan(u);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18, color: WarnaKuliner.marun),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'hapus',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, size: 18, color: WarnaKuliner.merahTeks),
                              SizedBox(width: 8),
                              Text('Hapus', style: TextStyle(color: WarnaKuliner.merahTeks)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              subtitle: u.komentar == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(u.komentar!, style: const TextStyle(color: WarnaKuliner.teks)),
                    ),
            ),
          ),
      ],
    );
  }

  Widget _judul(String s) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
    child: Text(
      s,
      style: const TextStyle(
        fontSize: 16.5,
        fontWeight: FontWeight.w800,
        color: WarnaKuliner.marunGelap,
      ),
    ),
  );

  Widget _baris(IconData ikon, String teks) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(ikon, size: 17, color: WarnaKuliner.marun),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(color: WarnaKuliner.teks, fontSize: 13.5),
          ),
        ),
      ],
    ),
  );
}

Widget _fotoMenu(String nama) {
  final slug = nama
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: Image.network(
      '${Uri.parse(apiBaseUrl).origin}/img/menu/$slug.jpg',
      width: 48,
      height: 48,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: 48,
        height: 48,
        color: WarnaKuliner.kremKartu,
        child: const Icon(Icons.restaurant_menu, size: 18, color: WarnaKuliner.marun),
      ),
    ),
  );
}
