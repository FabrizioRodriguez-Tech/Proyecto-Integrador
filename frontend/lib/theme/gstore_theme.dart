import 'package:flutter/material.dart';

//G-Store: paleta gamer (fondo oscuro con acentos neón)
class GStoreColors {
  static const Color purple = Color(0xFF7C4DFF); //acento principal
  static const Color neon = Color(0xFF00E5FF); //cian neón (precios, enlaces)
  static const Color background = Color(0xFF0F0F1A); //fondo casi negro
  static const Color surface = Color(0xFF1C1C2E); //tarjetas y burbujas
}

//Tema oscuro de toda la app
ThemeData gStoreTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: GStoreColors.purple,
      brightness: Brightness.dark,
      surface: GStoreColors.surface,
    ),
    scaffoldBackgroundColor: GStoreColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: GStoreColors.background,
      foregroundColor: Colors.white,
    ),
  );
}
