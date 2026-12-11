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
    this.sobreOscuro = false,
  });

  final double porcentaje;
  final String estado;
  final double alto;

  // Para cuando la barra va sobre la tarjeta con degradado (TarjetaDestacada):
  // ahi el fondo y el relleno normales casi no se ven, asi que se usan
  // tonos claros en vez de los colores de estado.
  final bool sobreOscuro;

  @override
  Widget build(BuildContext context) {
    Color color;
    if (sobreOscuro) {
      color = estado == 'exceeded' ? const Color(0xFFFF8C8F) : AppColors.highlight;
    } else {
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
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: alto,
        color: sobreOscuro ? Colors.white.withValues(alpha: .22) : context.surfaceColors.soft,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: (porcentaje.clamp(0, 100)) / 100,
          child: Container(color: color),
        ),
      ),
    );
  }
}
