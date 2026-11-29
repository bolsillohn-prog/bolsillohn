import 'package:flutter/material.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/tema.dart';

// Barra de progreso de presupuestos y metas: cambia de color segun el estado
// que devuelve el backend (ok, warning, exceeded).
class BarraProgreso extends StatelessWidget {
  const BarraProgreso({
    super.key,
    required this.porcentaje,
    this.estado = 'ok',
    this.alto = 7,
  });

  final double porcentaje;
  final String estado;
  final double alto;

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (estado) {
      case 'warning':
        color = AppColors.warn;
        break;
      case 'exceeded':
        color = AppColors.danger;
        break;
      default:
        color = Theme.of(context).colorScheme.primary;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: alto,
        color: context.surfaceColors.soft,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: (porcentaje.clamp(0, 100)) / 100,
          child: Container(color: color),
        ),
      ),
    );
  }
}
