import 'package:flutter/material.dart';
import 'package:bolsillohn/components/utils/tema.dart';

// El titulo + subtitulo que encabeza cada pantalla del flujo de acceso.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.titulo, required this.subtitulo});

  final String titulo;
  final String subtitulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              height: 1.12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitulo,
            style: TextStyle(fontSize: 13.5, color: context.surfaceColors.mutedInk),
          ),
        ],
      ),
    );
  }
}
