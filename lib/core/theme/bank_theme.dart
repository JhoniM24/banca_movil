import 'package:flutter/material.dart';

class SmartBankTheme {
  static const Color darkBlueBg = Color(0xFF0A1128); // Fondo de la app
  static const Color cardBlue = Color(0xFF1C2541);   // Contenedores y inputs
  static const Color amberGold = Color(0xFFF4B942);  // Botones primarios (Sign In, Reset)
  static const Color textWhite = Colors.white;
  static const Color textGray = Color(0xFF8B93A5);
  static const Color errorRed = Color(0xFFEF476F);   // Para credenciales inválidas

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: darkBlueBg,
      primaryColor: amberGold,
      colorScheme: const ColorScheme.dark(
        primary: amberGold,
        secondary: amberGold,
        surface: cardBlue,
        error: errorRed,
      ),
    );
  }
}