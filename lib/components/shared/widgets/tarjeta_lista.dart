import 'package:flutter/material.dart';

// Tarjeta con una lista de filas separadas por una linea fina, igual al
// ".card.lst" de los mockups (usado para movimientos, cuentas, etc).
class TarjetaLista extends StatelessWidget {
  const TarjetaLista({super.key, required this.hijos, this.padding});

  final List<Widget> hijos;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          children: [
            for (var i = 0; i < hijos.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              hijos[i],
            ],
          ],
        ),
      ),
    );
  }
}
