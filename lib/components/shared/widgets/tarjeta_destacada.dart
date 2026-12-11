import 'package:flutter/material.dart';
import 'package:bolsillohn/components/utils/colores.dart';

// La tarjeta con degradado
class TarjetaDestacada extends StatelessWidget {
  const TarjetaDestacada({
    super.key,
    required this.child,
    this.margenSuperior = 10,
  });

  final Widget child;
  final double margenSuperior;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: margenSuperior),
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.balanceGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: .35),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );
  }
}

// Version lista para usar del caso mas comun: una etiqueta chica arriba
// ("Saldo total", "Cuenta de cheques"...) y el monto grande debajo, los dos
// alineados a la izquierda (Inicio, Mis cuentas, Detalle de cuenta).
class TarjetaMontoDestacado extends StatelessWidget {
  const TarjetaMontoDestacado({
    super.key,
    required this.etiqueta,
    required this.valor,
    this.colorValor,
    this.tamanoValor = 32,
    this.esquina,
  });

  final String etiqueta;
  final String valor;
  final Color? colorValor;
  final double tamanoValor;

  // Elemento grande en la esquina superior derecha de la tarjeta,
  // independiente del alto de la etiqueta (ej. el icono de la cuenta).
  final Widget? esquina;

  @override
  Widget build(BuildContext context) {
    return TarjetaDestacada(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      etiqueta,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  if (esquina != null) const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                valor,
                style: TextStyle(
                  color: colorValor ?? Colors.white,
                  fontSize: tamanoValor,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
            ],
          ),
          if (esquina != null) Positioned(top: -6, right: 0, child: esquina!),
        ],
      ),
    );
  }
}
