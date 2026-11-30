import 'package:flutter/material.dart';

/// Palet warna resmi Kuliner Khas Medan — diselaraskan dengan tema Web (public/css/app.css).
class WarnaKuliner {
  static const marun = Color(0xFF6E1B26);
  static const marunGelap = Color(0xFF4A1019);
  static const emas = Color(0xFFC8962E);
  static const emasTerang = Color(0xFFE0B24C);
  static const krem = Color(0xFFFBF7F0);
  static const kremKartu = Color(0xFFF4ECE0);
  static const putih = Color(0xFFFFFFFF);
  static const teks = Color(0xFF261F1D);
  static const abu = Color(0xFF6E635D);
  static const garis = Color(0xFFEAE0D0);

  static const hijauBg = Color(0xFFE8F5E9);
  static const hijauTeks = Color(0xFF245731);
  static const kuningBg = Color(0xFFFDF3DC);
  static const kuningTeks = Color(0xFF8A5A1F);
  static const merahBg = Color(0xFFFDE8E6);
  static const merahTeks = Color(0xFF9B2C20);
}

ThemeData buatTemaKuliner() {
  final skema = ColorScheme.fromSeed(
    seedColor: WarnaKuliner.marun,
    primary: WarnaKuliner.marun,
    secondary: WarnaKuliner.emas,
    surface: WarnaKuliner.putih,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: WarnaKuliner.krem,
    appBarTheme: const AppBarTheme(
      backgroundColor: WarnaKuliner.marunGelap,
      foregroundColor: WarnaKuliner.putih,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: WarnaKuliner.putih,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    ),
    cardTheme: CardThemeData(
      color: WarnaKuliner.putih,
      elevation: 1.5,
      shadowColor: const Color(0x1F30180E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: WarnaKuliner.garis),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: WarnaKuliner.marun,
        foregroundColor: WarnaKuliner.putih,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: WarnaKuliner.putih,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: WarnaKuliner.garis),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: WarnaKuliner.garis),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: WarnaKuliner.emas, width: 2),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: WarnaKuliner.emas,
      foregroundColor: Color(0xFF2B1A05),
    ),
    dividerTheme: const DividerThemeData(color: WarnaKuliner.garis, thickness: 1),
  );
}

/// Badge status halal dengan warna sesuai di web (.label.halal / .belum / .nonhalal).
class BadgeHalal extends StatelessWidget {
  final String? infoHalal;
  const BadgeHalal({super.key, required this.infoHalal});

  @override
  Widget build(BuildContext context) {
    final teks = (infoHalal ?? '').trim();
    if (teks.isEmpty) return const SizedBox.shrink();

    final rendah = teks.toLowerCase();
    final Color bg;
    final Color fg;
    final IconData ikon;

    if (rendah.contains('non')) {
      bg = WarnaKuliner.merahBg;
      fg = WarnaKuliner.merahTeks;
      ikon = Icons.info_outline;
    } else if (rendah.contains('halal') && !rendah.contains('belum')) {
      bg = WarnaKuliner.hijauBg;
      fg = WarnaKuliner.hijauTeks;
      ikon = Icons.verified;
    } else {
      bg = WarnaKuliner.kuningBg;
      fg = WarnaKuliner.kuningTeks;
      ikon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 13, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              teks,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
