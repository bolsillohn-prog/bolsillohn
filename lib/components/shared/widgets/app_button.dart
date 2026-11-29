import 'package:flutter/material.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/tema.dart';

enum AppButtonKind { primario, secundario, contorno, peligro }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.texto,
    required this.onPressed,
    this.kind = AppButtonKind.primario,
    this.cargando = false,
    this.icono,
    this.expandido = true,
  });

  final String texto;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final bool cargando;
  final IconData? icono;
  final bool expandido;

  @override
  Widget build(BuildContext context) {
    final deshabilitado = cargando || onPressed == null;
    final child = cargando
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: kind == AppButtonKind.contorno
                  ? Theme.of(context).colorScheme.primary
                  : Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icono != null) ...[
                Icon(icono, size: 18),
                const SizedBox(width: 8),
              ],
              Text(texto),
            ],
          );

    Widget boton;
    switch (kind) {
      case AppButtonKind.primario:
        boton = ElevatedButton(
          onPressed: deshabilitado ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: EdgeInsets.zero,
          ).copyWith(elevation: const WidgetStatePropertyAll(0)),
          child: Ink(
            decoration: ShapeDecoration(
              gradient: deshabilitado ? null : AppColors.balanceGradient,
              color: deshabilitado ? AppColors.mutedInkLight.withValues(alpha: .3) : null,
              shape: const StadiumBorder(),
            ),
            child: Container(
              alignment: Alignment.center,
              height: 52,
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
                child: IconTheme(
                  data: const IconThemeData(color: Colors.white),
                  child: child,
                ),
              ),
            ),
          ),
        );
        break;
      case AppButtonKind.secundario:
        boton = ElevatedButton(
          onPressed: deshabilitado ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: context.surfaceColors.soft,
            foregroundColor: Theme.of(context).colorScheme.primary,
            elevation: 0,
            minimumSize: const Size.fromHeight(52),
            shape: const StadiumBorder(),
          ),
          child: child,
        );
        break;
      case AppButtonKind.contorno:
        boton = OutlinedButton(
          onPressed: deshabilitado ? null : onPressed,
          child: child,
        );
        break;
      case AppButtonKind.peligro:
        boton = ElevatedButton(
          onPressed: deshabilitado ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size.fromHeight(52),
            shape: const StadiumBorder(),
          ),
          child: child,
        );
        break;
    }

    return expandido ? SizedBox(width: double.infinity, child: boton) : boton;
  }
}
