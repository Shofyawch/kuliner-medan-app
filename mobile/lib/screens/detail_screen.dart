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

  Future<void> _tulisUlasan() async {
    final r = _r;
    if (r == null) return;
    var bintang = 5;
    final komentar = TextEditingController();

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
                'Ulasan untuk ${r.nama}',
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
                child: const Text('Kirim Ulasan'),
              ),
            ],
          ),
        ),
      ),
    );

    if (kirim != true || !mounted) return;
    try {
      await Api.instance.tulisUlasan(r.id, bintang, komentar.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ulasan terkirim.'),
          backgroundColor: WarnaKuliner.hijauTeks,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _muat();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: WarnaKuliner.marunGelap,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nama),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: ColoredBox(color: WarnaKuliner.emas, child: SizedBox(height: 2, width: double.infinity)),
        ),
        actions: [
          if (_r?.linkMaps != null && _r!.linkMaps!.isNotEmpty)
            IconButton(
              tooltip: 'Buka di Google Maps',
              icon: const Icon(Icons.map_outlined, color: WarnaKuliner.emasTerang),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _r!.linkMaps!));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Link Maps disalin ke clipboard!'),
                    backgroundColor: WarnaKuliner.hijauTeks,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          IconButton(
            tooltip: 'Salin nama restoran',
            icon: const Icon(Icons.share_outlined, color: WarnaKuliner.emasTerang),
            onPressed: () {
              final r = _r;
              if (r == null) return;
              final teks = '${r.nama}\n${r.alamat}, ${r.kecamatan}\n⭐ ${r.rating.toStringAsFixed(1)} · ${r.hargaLabel}';
              Clipboard.setData(ClipboardData(text: teks));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Info restoran disalin!'),
                  backgroundColor: WarnaKuliner.hijauTeks,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: r == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _tulisUlasan,
              icon: const Icon(Icons.rate_review),
              label: const Text(
                'Tulis Ulasan',
                style: TextStyle(fontWeight: FontWeight.w700),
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
