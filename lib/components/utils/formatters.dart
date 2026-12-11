import 'package:intl/intl.dart';

// BolsilloHN trabaja siempre en lempiras (HNL).
class Formatters {
  static final NumberFormat _money = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'L ',
    decimalDigits: 2,
  );

  static final NumberFormat _moneyRound = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'L ',
    decimalDigits: 0,
  );

  static String money(num value, {bool decimals = true}) {
    return decimals ? _money.format(value) : _moneyRound.format(value);
  }

  static final NumberFormat _montoEditable = NumberFormat('#,##0.00', 'en_US');

  // Monto sin símbolo de moneda pero con separador de miles, para precargar
  // un campo editable (el usuario ya ve "1,234.00" en vez de "1234.00").
  static String montoEditable(num value) => _montoEditable.format(value);

  static const List<String> _months = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];

  static const List<String> _monthsLong = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  static const List<String> _weekdays = [
    'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo',
  ];

  static const List<String> _weekdaysAbrev = [
    'lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom',
  ];

  static String dateShort(DateTime date) {
    return '${date.day} ${_months[date.month - 1]}';
  }

  static String dateLong(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    return '$weekday ${date.day} de ${_monthsLong[date.month - 1]} ${date.year}';
  }

  // Version corta de la fecha para filas angostas (Detalle de movimiento):
  // "sáb, 28 nov 2026" en vez de "sábado 28 de noviembre 2026".
  static String dateMedium(DateTime date) {
    final weekday = _weekdaysAbrev[date.weekday - 1];
    return '$weekday, ${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  // "hace 5 min", "hace 3 h", "hace 2 d" para listas cortas como notificaciones.
  static String tiempoRelativo(DateTime date) {
    final diferencia = DateTime.now().difference(date);
    if (diferencia.inMinutes < 1) return 'ahora';
    if (diferencia.inMinutes < 60) return 'hace ${diferencia.inMinutes} min';
    if (diferencia.inHours < 24) return 'hace ${diferencia.inHours} h';
    if (diferencia.inDays < 7) return 'hace ${diferencia.inDays} d';
    return dateShort(date);
  }

  static String monthLabel(DateTime date) {
    final name = _monthsLong[date.month - 1];
    final capitalized = name[0].toUpperCase() + name.substring(1);
    return '$capitalized ${date.year}';
  }

  static String apiDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String apiMonth(DateTime date) {
    return DateFormat('yyyy-MM').format(date);
  }

  static String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    final visible = name.length <= 3 ? name.substring(0, 1) : name.substring(0, 3);
    return '$visible***@${parts[1]}';
  }

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final letters = parts.take(2).map((p) => p.isNotEmpty ? p[0] : '').join();
    return letters.toUpperCase();
  }
}
