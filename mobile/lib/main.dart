import 'package:flutter/material.dart';

import 'api.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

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
      title: 'Kuliner Medan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFE91E63),
        useMaterial3: true,
      ),
      home: Api.instance.sudahLogin ? const HomeScreen() : const LoginScreen(),
    );
  }
}
