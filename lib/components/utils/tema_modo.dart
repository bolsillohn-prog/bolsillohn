import 'package:flutter/material.dart';

ThemeMode temaModoDesdeTexto(String? valor) {
  switch (valor) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

String temaModoATexto(ThemeMode modo) {
  switch (modo) {
    case ThemeMode.light:
      return 'light';
    case ThemeMode.dark:
      return 'dark';
    case ThemeMode.system:
      return 'system';
  }
}
