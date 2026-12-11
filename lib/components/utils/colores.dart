import 'package:flutter/material.dart';

// Paleta de colores
class AppColors {
  static const Color primary = Color(0xFF334155);
  static const Color primaryLight = Color(0xFF64748B);
  static const Color primaryDark = Color(0xFF1E293B);
  static const Color primaryDarkMode = Color(0xFFCBD5E1);
  static const Color highlight = Color(0xFFA5F3FC);

  // Color del logo (la billetera), usado para resaltar selecciones
  // (chips de filtro, checkmarks, checkboxes, switches) en ambos temas.
  static const Color acento = Color(0xFF9F4331);

  static const Color ok = Color(0xFF12A971);
  static const Color danger = Color(0xFFE5484D);
  static const Color warn = Color(0xFFE08A00);

  static const Color bgLight = Color(0xFFF6F7FA);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color softLight = Color(0xFFEDEFF4);
  static const Color mutedLight = Color(0xFFE9EBF0);
  static const Color borderLight = Color(0xFFE1E4EA);
  static const Color inkLight = Color(0xFF14122B);
  static const Color mutedInkLight = Color(0xFF6E7488);

  static const Color bgDark = Color(0xFF0E1117);
  static const Color cardDark = Color(0xFF1A1F29);
  static const Color softDark = Color(0xFF232935);
  static const Color mutedDark = Color(0xFF1F242E);
  static const Color borderDark = Color(0xFF2B313D);
  static const Color inkDark = Color(0xFFF1F2F6);
  static const Color mutedInkDark = Color(0xFF9AA2B1);

  static const List<Color> gradient = [
    primaryLight,
    primary,
    primaryDark,
  ];

  static const List<Color> categoryColors = [
    Color(0xFF334155),
    Color(0xFF64748B),
    Color(0xFF14B8A6),
    Color(0xFFFF7A45),
    Color(0xFFF5B70A),
    Color(0xFFEC4899),
  ];

  static LinearGradient get balanceGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradient,
      );
}
