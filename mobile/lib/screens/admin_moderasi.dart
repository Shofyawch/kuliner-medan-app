import 'package:flutter/material.dart';

import '../api.dart';
import '../tema.dart';
import 'admin_umum.dart';

Widget _kartuUlasan({
  required String judul,
  required String penulis,
  required int rating,
  required String isi,
  required String waktu,
  required VoidCallback hapus,
}) {
  return Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    child: ListTile(
      title: Text(judul, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$penulis  ${'★' * rating.clamp(0, 5)}'),
          Text(isi),
          Text(waktu, style: const TextStyle(fontSize: 11)),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete, color: WarnaKuliner.merahTeks),
        onPressed: hapus,
      ),
    ),
  );
}

class TabUlasan extends StatelessWidget {
  final VoidCallback berubah;
  const TabUlasan({super.key, required this.berubah});

  @override
  Widget build(BuildContext context) {
    return DaftarHalaman(
      path: '/ulasan',
      satuan: 'ulasan',
      kartu: (u, muatUlang) => _kartuUlasan(
        judul: '${u['restoran']}',
        penulis: '${u['pengguna']}',
        rating: (u['rating'] as num).toInt(),
        isi: '${u['komentar'] ?? '-'}',
        waktu: '${u['dibuat'] ?? ''}',
        hapus: () async {
          if (!await yakinHapus(context, 'Hapus ulasan ini?')) return;
          try {
            await Api.instance.panggil('DELETE', '/ulasan/${u['id']}');
            if (context.mounted) infoAdmin(context, 'Ulasan dihapus.');
            muatUlang();
            berubah();
          } catch (e) {
            if (context.mounted) galatAdmin(context, e);
          }
        },
      ),
    );
  }
}

class TabUlasanHotel extends StatefulWidget {
  const TabUlasanHotel({super.key});
  @override
  State<TabUlasanHotel> createState() => _TabUlasanHotelState();
}

class _TabUlasanHotelState extends State<TabUlasanHotel> {
  List<Map<String, dynamic>> _hotel = [];
  String _dipilih = '';
  int _versi = 0;

  @override
  void initState() {
    super.initState();
    _muatHotel();
  }

  Future<void> _muatHotel() async {
    try {
      final body = await Api.instance.panggil('GET', '/hotel');
      if (!mounted) return;
      setState(() {
        _hotel = (body['data'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      });
    } catch (_) {
      // Filter hotel tidak wajib.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _dipilih,
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Semua penginapan'),
                    ),
                    for (final h in _hotel)
                      DropdownMenuItem(
                        value: '${h['id']}',
                        child: Text('${h['nama']}',
                            overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() => _dipilih = v ?? ''),
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang',
                icon: const Icon(Icons.refresh),
                onPressed: () => setState(() => _versi++),
              ),
            ],
          ),
        ),
        Expanded(
          child: DaftarHalaman(
            key: ValueKey('$_dipilih-$_versi'),
            path: '/hotel/ulasan',
            query: {'hotel_id': _dipilih},
            satuan: 'ulasan penginapan (API Singgah Medan)',
            kartu: (u, muatUlang) => _kartuUlasan(
              judul: '${u['hotel']}',
              penulis: '${u['penulis']}',
              rating: (u['rating'] as num).toInt(),
              isi: [u['judul'], u['isi']]
                  .where((t) => t != null && '$t'.isNotEmpty)
                  .join('\n'),
              waktu: '${u['dibuat'] ?? ''}',
              hapus: () async {
                if (!await yakinHapus(
                  context,
                  'Hapus ulasan ini dari server Singgah Medan?',
                )) {
                  return;
                }
                try {
                  await Api.instance.panggil(
                    'DELETE',
                    '/hotel/ulasan/${u['id']}',
                    query: {'hotel_id': '${u['hotel_id']}'},
                  );
                  if (context.mounted) infoAdmin(context, 'Ulasan dihapus.');
                  muatUlang();
                } catch (e) {
                  if (context.mounted) galatAdmin(context, e);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class TabLog extends StatefulWidget {
  const TabLog({super.key});
  @override
  State<TabLog> createState() => _TabLogState();
}

class _TabLogState extends State<TabLog> {
  String _arah = '';
  int _versi = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _arah,
                  items: const [
                    DropdownMenuItem(value: '', child: Text('Semua arah')),
                    DropdownMenuItem(
                        value: 'masuk', child: Text('Masuk (ke API kita)')),
                    DropdownMenuItem(
                        value: 'keluar',
                        child: Text('Keluar (ke Singgah Medan)')),
                  ],
                  onChanged: (v) => setState(() => _arah = v ?? ''),
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang',
                icon: const Icon(Icons.refresh),
                onPressed: () => setState(() => _versi++),
              ),
            ],
          ),
        ),
        Expanded(
          child: DaftarHalaman(
            key: ValueKey('$_arah-$_versi'),
            path: '/log-integrasi',
            query: {'arah': _arah},
            perHalaman: 20,
            satuan: 'catatan pertukaran data',
            kartu: (x, _) {
              final kode = (x['status_code'] as num?)?.toInt();
              final ok = kode != null && kode >= 200 && kode < 300;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 5),
                child: ListTile(
                  title: Text('${x['metode']} ${x['endpoint']}'),
                  subtitle: Text(
                    [
                      '${x['arah']} · ${x['jumlah_data'] ?? '-'} data · ${x['durasi_ms'] ?? '-'} ms',
                      if (x['parameter'] != null) '${x['parameter']}',
                      if (x['keterangan'] != null) '${x['keterangan']}',
                      '${x['dibuat']}',
                    ].join('\n'),
                  ),
                  trailing: Text(
                    '${kode ?? '-'}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ok
                          ? WarnaKuliner.hijauTeks
                          : WarnaKuliner.merahTeks,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
