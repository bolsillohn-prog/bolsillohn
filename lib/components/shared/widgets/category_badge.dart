import 'package:flutter/material.dart';
import 'package:bolsillohn/components/utils/iconos_categoria.dart';

// El icono circular de color que identifica una categoria.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.icono,
    required this.colorHex,
    this.nombre,
    this.tamano = 38,
  });

  final String? icono;
  final String? colorHex;
  final String? nombre;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final color = IconosCategoria.color(colorHex);
    return Container(
      width: tamano,
      height: tamano,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(tamano * 0.36),
      ),
      child: Icon(
        IconosCategoria.icono(icono, nombre),
        color: color,
        size: tamano * 0.5,
      ),
    );
  }
}
