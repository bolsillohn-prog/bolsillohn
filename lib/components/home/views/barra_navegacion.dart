import 'package:flutter/material.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/tema.dart';

// Barra inferior flotante 
class BarraNavegacion extends StatelessWidget {
  const BarraNavegacion({
    super.key,
    required this.indiceActual,
    required this.onTap,
    required this.onAgregar,
  });

  final int indiceActual;
  final ValueChanged<int> onTap;
  final VoidCallback onAgregar;

  static const _items = [
    (Icons.home_rounded, 'Inicio'),
    (Icons.receipt_long_rounded, 'Movimientos'),
    (Icons.bar_chart_rounded, 'Reportes'),
    (Icons.menu_rounded, 'Más'),
  ];

  @override
  Widget build(BuildContext context) {
    final primario = Theme.of(context).colorScheme.primary;
    final muted = context.surfaceColors.mutedInk;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: context.surfaceColors.card,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: .18),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            _tab(0, primario, muted),
            _tab(1, primario, muted),
            _botonAgregar(),
            _tab(2, primario, muted),
            _tab(3, primario, muted),
          ],
        ),
      ),
    );
  }

  Widget _tab(int index, Color primario, Color muted) {
    final activo = indiceActual == index;
    final (icono, etiqueta) = _items[index];
    final color = activo ? primario : muted;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        borderRadius: BorderRadius.circular(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: activo ? color.withValues(alpha: .12) : null,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Icon(icono, color: color, size: 20),
            ),
            const SizedBox(height: 3),
            Text(
              etiqueta,
              style: TextStyle(fontSize: 9.5, color: color, fontWeight: activo ? FontWeight.w700 : FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botonAgregar() {
    return Expanded(
      child: GestureDetector(
        onTap: onAgregar,
        child: Center(
          child: Container(
            width: 50,
            height: 50,
            margin: const EdgeInsets.only(bottom: 22),
            decoration: BoxDecoration(
              gradient: AppColors.balanceGradient,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: .45),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}
