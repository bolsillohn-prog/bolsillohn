import 'package:flutter/material.dart';

// El backend guarda el icono de cada categoria como un nombre corto
// (icon: "food", "car", ...). Este mapa lo traduce a un Icon de Flutter.
//
// Las 15 categorias base las crea el backend con su propio nombre de icono,
// que no siempre coincide con las claves de abajo (pensadas para las que
// crea la app). Cuando no hay coincidencia, se infiere el icono a partir
// del nombre de la categoria (en espanol, bastante predecible) en vez de
// mostrar siempre el mismo icono generico.
class IconosCategoria {
  static const Map<String, IconData> _mapa = {
    'food': Icons.restaurant_outlined,
    'car': Icons.directions_car_outlined,
    'home': Icons.home_outlined,
    'bolt': Icons.bolt_outlined,
    'heart': Icons.favorite_outline,
    'game': Icons.sports_esports_outlined,
    'fun': Icons.sports_esports_outlined,
    'book': Icons.menu_book_outlined,
    'bag': Icons.shopping_bag_outlined,
    'shop': Icons.shopping_bag_outlined,
    'gift': Icons.card_giftcard_outlined,
    'coffee': Icons.coffee_outlined,
    'cafe': Icons.coffee_outlined,
    'pet': Icons.pets_outlined,
    'brief': Icons.work_outline,
    'sal': Icons.work_outline,
    'dollar': Icons.attach_money,
    'free': Icons.attach_money,
    'tag': Icons.sell_outlined,
    'wallet': Icons.account_balance_wallet_outlined,
    'bank': Icons.account_balance_outlined,
    'card': Icons.credit_card_outlined,
    'cash': Icons.payments_outlined,
    'phone': Icons.smartphone_outlined,
    'plane': Icons.flight_outlined,
    'health': Icons.local_hospital_outlined,
    'edu': Icons.school_outlined,
    'swap': Icons.swap_horiz_rounded,
  };

  // (fragmento del nombre en espanol, icono). Se revisa en orden y se usa
  // el primero que aparezca dentro del nombre de la categoria.
  static const List<(String, IconData)> _porNombre = [
    ('aliment', Icons.restaurant_outlined),
    ('comida', Icons.restaurant_outlined),
    ('restaur', Icons.restaurant_outlined),
    ('transport', Icons.directions_car_outlined),
    ('gasolina', Icons.directions_car_outlined),
    ('combust', Icons.directions_car_outlined),
    ('hogar', Icons.home_outlined),
    ('vivienda', Icons.home_outlined),
    ('alquiler', Icons.home_outlined),
    ('renta', Icons.home_outlined),
    ('salud', Icons.local_hospital_outlined),
    ('médic', Icons.local_hospital_outlined),
    ('medic', Icons.local_hospital_outlined),
    ('farmac', Icons.local_hospital_outlined),
    ('educ', Icons.school_outlined),
    ('colegio', Icons.school_outlined),
    ('universidad', Icons.school_outlined),
    ('escuela', Icons.school_outlined),
    ('entreten', Icons.sports_esports_outlined),
    ('ocio', Icons.sports_esports_outlined),
    ('diversi', Icons.sports_esports_outlined),
    ('servicio', Icons.bolt_outlined),
    ('electric', Icons.bolt_outlined),
    ('agua', Icons.bolt_outlined),
    ('luz', Icons.bolt_outlined),
    ('internet', Icons.bolt_outlined),
    ('ropa', Icons.shopping_bag_outlined),
    ('compra', Icons.shopping_bag_outlined),
    ('regalo', Icons.card_giftcard_outlined),
    ('mascota', Icons.pets_outlined),
    ('café', Icons.coffee_outlined),
    ('cafe', Icons.coffee_outlined),
    ('ahorro', Icons.savings_outlined),
    ('sueldo', Icons.work_outline),
    ('salario', Icons.work_outline),
    ('nómina', Icons.work_outline),
    ('nomina', Icons.work_outline),
    ('freelance', Icons.attach_money),
    ('negocio', Icons.attach_money),
    ('venta', Icons.attach_money),
    ('viaje', Icons.flight_outlined),
    ('vacac', Icons.flight_outlined),
    ('seguro', Icons.shield_outlined),
    ('impuesto', Icons.receipt_long_outlined),
    ('deuda', Icons.credit_card_outlined),
    ('préstamo', Icons.credit_card_outlined),
    ('prestamo', Icons.credit_card_outlined),
    ('cuota', Icons.credit_card_outlined),
    ('suscripci', Icons.subscriptions_outlined),
    ('libro', Icons.menu_book_outlined),
    ('lectura', Icons.menu_book_outlined),
  ];

  static IconData icono(String? nombreIcono, [String? nombreCategoria]) {
    final porIcono = _mapa[nombreIcono?.toLowerCase()];
    if (porIcono != null) return porIcono;

    final nombre = nombreCategoria?.toLowerCase();
    if (nombre != null) {
      for (final (fragmento, icono) in _porNombre) {
        if (nombre.contains(fragmento)) return icono;
      }
    }
    return Icons.category_outlined;
  }

  static Color color(String? hex) {
    if (hex == null || hex.isEmpty) return const Color(0xFF334155);
    var limpio = hex.replaceAll('#', '');
    if (limpio.length == 6) limpio = 'FF$limpio';
    return Color(int.tryParse(limpio, radix: 16) ?? 0xFF334155);
  }
}
