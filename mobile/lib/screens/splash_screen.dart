import 'package:flutter/material.dart';

import '../api.dart';
import '../tema.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// Splash screen — ditampilkan sebentar saat app pertama dibuka.
/// Cek apakah token masih valid, lalu redirect ke Home atau Login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
    _cekSession();
  }

  Future<void> _cekSession() async {
    // Tunggu animasi selesai minimal 1.4 detik
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;

    final sudahLogin = Api.instance.sudahLogin;
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            sudahLogin ? const HomeScreen() : const LoginScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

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
          child: FadeTransition(
            opacity: _fade,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: WarnaKuliner.emas.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: WarnaKuliner.emas, width: 2.5),
                    ),
                    child: const Icon(
                      Icons.ramen_dining,
                      size: 50,
                      color: WarnaKuliner.emasTerang,
                    ),
                  ),
                  const SizedBox(height: 20),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                      children: [
                        TextSpan(
                          text: 'Kuliner ',
                          style: TextStyle(color: WarnaKuliner.putih),
                        ),
                        TextSpan(
                          text: 'Medan',
                          style: TextStyle(color: WarnaKuliner.emasTerang),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Cita rasa legendaris Kota Medan',
                    style: TextStyle(
                      color: Color(0xFFF3E3C9),
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 48),
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      color: WarnaKuliner.emasTerang,
                      strokeWidth: 2.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
