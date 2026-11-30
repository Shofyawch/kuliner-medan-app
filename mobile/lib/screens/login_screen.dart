import 'package:flutter/material.dart';

import '../api.dart';
import '../tema.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _modeDaftar = false;
  bool _lihatSandi = false;
  bool _loading = false;

  Future<void> _submit() async {
    final u = _user.text.trim();
    final p = _pass.text;
    if (u.isEmpty || p.isEmpty) {
      _pesan('Isi username dan password.');
      return;
    }
    setState(() => _loading = true);
    try {
      if (_modeDaftar) {
        await Api.instance.daftar(u, p);
      }
      await Api.instance.login(u, p);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      _pesan(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _pesan(String s) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(s),
      backgroundColor: WarnaKuliner.marunGelap,
      behavior: SnackBarBehavior.floating,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [WarnaKuliner.marun, WarnaKuliner.marunGelap],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        color: WarnaKuliner.emas.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                        border: Border.all(color: WarnaKuliner.emas, width: 2),
                      ),
                      child: const Icon(
                        Icons.ramen_dining,
                        size: 40,
                        color: WarnaKuliner.emasTerang,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Kuliner Khas Medan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: WarnaKuliner.putih,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _modeDaftar
                          ? 'Buat akun untuk menulis ulasan kuliner'
                          : 'Jelajahi cita rasa legendaris Kota Medan',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFFF3E3C9),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: WarnaKuliner.krem,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: WarnaKuliner.emas, width: 1.5),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 24,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _modeDaftar ? 'Daftar Akun Baru' : 'Masuk ke Akun',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: WarnaKuliner.marunGelap,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _user,
                            decoration: const InputDecoration(
                              labelText: 'Username',
                              prefixIcon: Icon(Icons.person_outline, color: WarnaKuliner.marun),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _pass,
                            obscureText: !_lihatSandi,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              helperText: _modeDaftar ? 'Minimal 8 karakter' : null,
                              prefixIcon: const Icon(Icons.lock_outline, color: WarnaKuliner.marun),
                              suffixIcon: IconButton(
                                tooltip: _lihatSandi ? 'Sembunyikan sandi' : 'Lihat sandi',
                                icon: Icon(
                                  _lihatSandi ? Icons.visibility_off : Icons.visibility,
                                  color: WarnaKuliner.abu,
                                ),
                                onPressed: () => setState(() => _lihatSandi = !_lihatSandi),
                              ),
                            ),
                            onSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _loading ? null : _submit,
                            child: _loading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: WarnaKuliner.putih,
                                    ),
                                  )
                                : Text(_modeDaftar ? 'Daftar Sekarang' : 'Masuk'),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => setState(() => _modeDaftar = !_modeDaftar),
                            style: TextButton.styleFrom(
                              foregroundColor: WarnaKuliner.marun,
                            ),
                            child: Text(
                              _modeDaftar
                                  ? 'Sudah punya akun? Masuk di sini'
                                  : 'Belum punya akun? Daftar gratis',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
