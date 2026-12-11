import 'package:flutter/services.dart';

// Agrupa la parte entera con comas mientras el usuario escribe un monto
// ("1234.5" -> "1,234.5"), sin tocar los decimales. Los campos que leen el
// valor deben quitar las comas antes de hacer double.tryParse.
class MilesInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final texto = newValue.text.replaceAll(',', '');
    if (texto.isEmpty) return newValue.copyWith(text: '');

    final partes = texto.split('.');
    final entero = partes[0].replaceAll(RegExp(r'[^0-9]'), '');
    final decimal = partes.length > 1 ? partes[1].replaceAll(RegExp(r'[^0-9]'), '') : null;

    final buffer = StringBuffer();
    for (var i = 0; i < entero.length; i++) {
      final posDesdeFinal = entero.length - i;
      buffer.write(entero[i]);
      if (posDesdeFinal > 1 && posDesdeFinal % 3 == 1) buffer.write(',');
    }

    var formateado = buffer.toString();
    if (decimal != null) formateado += '.$decimal';

    return TextEditingValue(
      text: formateado,
      selection: TextSelection.collapsed(offset: formateado.length),
    );
  }
}
