import 'package:flutter/material.dart';

// Logo de la app (assets/images/logobolsillo.png). Se usa en el login.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.tamano = 56});

  final double tamano;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamano,
      height: tamano,
      child: Image.asset('assets/images/logobolsillo.png', fit: BoxFit.contain),
    );
  }
}
