import 'package:flutter/material.dart';

import '../api.dart';
import '../tema.dart';
import 'admin_moderasi.dart';
import 'admin_restoran.dart';

/// Dashboard admin, meniru halaman /admin di web.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String _restoran = '-';
  String _kategori = '-';
  String _ulasan = '-';

  @override
  void initState() {
    super.initState();
    _muatAngka();
  }

  Future<void> _muatAngka() async {
    try {
      final api = Api.instance;
      final r = await api.panggil('GET', '/restoran', query: {'per_page': '1'});
      final k = await api.panggil('GET', '/kategori');
      final u = await api.panggil('GET', '/ulasan', query: {'per_page': '1'});
      if (!mounted) return;
      setState(() {
        _restoran = '${r['meta']['total']}';
        _kategori = '${(k['data'] as List).length}';
        _ulasan = '${u['meta']['total']}';
      });
    } catch (_) {
      // Angka ringkasan tidak wajib.
    }
  }

  Widget _angka(String nilai, String label) => Expanded(
        child: Column(
          children: [
            Text(
              nilai,
              style: const TextStyle(
                color: WarnaKuliner.emasTerang,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(label, style: const TextStyle(color: WarnaKuliner.putih)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(title: const Text('Dapur Admin')),
        body: Column(
          children: [
            Container(
              color: WarnaKuliner.marun,
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    'Horas, ${Api.instance.username ?? 'admin'}!',
                    style: const TextStyle(color: WarnaKuliner.putih),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _angka(_restoran, 'restoran'),
                      _angka(_kategori, 'kategori'),
                      _angka(_ulasan, 'ulasan'),
                    ],
                  ),
                ],
              ),
            ),
            const TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: 'Restoran'),
                Tab(text: 'Ulasan Restoran'),
                Tab(text: 'Ulasan Penginapan'),
                Tab(text: 'Log Integrasi'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  TabRestoran(berubah: _muatAngka),
                  TabUlasan(berubah: _muatAngka),
                  const TabUlasanHotel(),
                  const TabLog(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
