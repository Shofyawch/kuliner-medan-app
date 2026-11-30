import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';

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
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      icon: Icon(
                        i <= bintang ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 32,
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
                  hintText: 'Komentar (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Kirim'),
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
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Ulasan terkirim.')));
      _muat();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    return Scaffold(
      appBar: AppBar(title: Text(widget.nama)),
      floatingActionButton: r == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _tulisUlasan,
              icon: const Icon(Icons.rate_review),
              label: const Text('Tulis ulasan'),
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
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(onRefresh: _muat, child: _isi(r)),
    );
  }

  Widget _isi(Restoran r) {
    final tema = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        if (r.foto != null && r.foto!.isNotEmpty)
          Image.network(
            r.foto!,
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.nama, style: tema.headlineSmall),
              const SizedBox(height: 4),
              Text('${r.kategori} · ${r.jenisMasakan}'),
              const SizedBox(height: 8),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 18),
                  Text(
                    '${r.rating.toStringAsFixed(1)} Google (${r.jumlahUlasan})',
                  ),
                  if (r.ratingWeb != null)
                    Text(
                      '· ${r.ratingWeb!.toStringAsFixed(1)} pengunjung (${r.jumlahUlasanWeb})',
                    ),
                ],
              ),
              const SizedBox(height: 8),
              _baris(Icons.place, '${r.alamat}, ${r.kecamatan}'),
              _baris(Icons.payments, r.hargaLabel),
              if (r.noTelepon != null && r.noTelepon!.isNotEmpty)
                _baris(Icons.phone, r.noTelepon!),
              if (r.infoHalal != null && r.infoHalal!.isNotEmpty)
                _baris(
                  Icons.info_outline,
                  'Info halal: ${r.infoHalal} (belum tentu terverifikasi)',
                ),
              if (r.deskripsi != null && r.deskripsi!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(r.deskripsi!),
              ],
            ],
          ),
        ),
        const Divider(),
        _judul('Menu (${r.menu.length})'),
        if (r.menu.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Belum ada menu.'),
          ),
        for (final m in r.menu)
          ListTile(
            dense: true,
            title: Text(m.nama),
            subtitle: m.kategori == null ? null : Text(m.kategori!),
            trailing: Text(rupiah(m.harga)),
          ),
        const Divider(),
        _judul('Ulasan pengunjung (${_ulasan.length})'),
        if (_ulasan.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Belum ada ulasan.'),
          ),
        for (final u in _ulasan)
          ListTile(
            leading: CircleAvatar(
              child: Text(
                u.pengguna.isEmpty ? '?' : u.pengguna[0].toUpperCase(),
              ),
            ),
            title: Row(
              children: [
                Expanded(child: Text(u.pengguna)),
                for (var i = 0; i < u.rating; i++)
                  const Icon(Icons.star, size: 14, color: Colors.amber),
              ],
            ),
            subtitle: u.komentar == null ? null : Text(u.komentar!),
          ),
      ],
    );
  }

  Widget _judul(String s) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Text(s, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _baris(IconData ikon, String teks) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(ikon, size: 18),
        const SizedBox(width: 6),
        Expanded(child: Text(teks)),
      ],
    ),
  );
}
