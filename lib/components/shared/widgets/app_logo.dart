import 'package:flutter/material.dart';
import 'package:bolsillohn/components/utils/colores.dart';

// Simula el logo de la app, igual al "logo" de los mockups. Se usa en la pantalla de inicio y en el menu "Mas".
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.tamano = 56, this.sobreOscuro = false});

  final double tamano;
  final bool sobreOscuro;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: sobreOscuro ? null : AppColors.balanceGradient,
        color: sobreOscuro ? Colors.white.withValues(alpha: .14) : null,
        borderRadius: BorderRadius.circular(tamano * 0.28),
      ),
      child: Text(
        'B',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: tamano * 0.5,
        ),
      ),
    );
  }
}
