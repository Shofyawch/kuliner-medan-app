import 'package:flutter/material.dart';

import 'api.dart';
import 'screens/splash_screen.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Api.instance.muatSesi();
  runApp(const KulinerMedanApp());
}

class KulinerMedanApp extends StatelessWidget {
  const KulinerMedanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kuliner Khas Medan',
      debugShowCheckedModeBanner: false,
      theme: buatTemaKuliner(),
      home: const SplashScreen(),
    );
  }
}
