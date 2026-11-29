import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/tema.dart';
import 'package:bolsillohn/components/utils/tema_modo.dart';


class AparienciaView extends StatefulWidget {
  const AparienciaView({super.key});

  @override
  State<AparienciaView> createState() => _AparienciaViewState();
}

class _AparienciaViewState extends State<AparienciaView> {
  ThemeMode _modo = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _cargarPreferencia();
  }

  Future<void> _cargarPreferencia() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _modo = temaModoDesdeTexto(prefs.getString(prefThemeMode)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Apariencia')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            _opcion('Claro', ThemeMode.light),
            const SizedBox(height: 10),
            _opcion('Oscuro', ThemeMode.dark),
            const SizedBox(height: 10),
            _opcion('Según el sistema', ThemeMode.system),
          ],
        ),
      ),
    );
  }

  Widget _opcion(String texto, ThemeMode modo) {
    final activo = _modo == modo;
    return InkWell(
      onTap: () => _elegir(modo),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.surfaceColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: activo ? Theme.of(context).colorScheme.primary : context.surfaceColors.border,
            width: activo ? 1.8 : 1.3,
          ),
        ),
        child: Row(
          children: [
            Expanded(child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600))),
            Icon(
              activo ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: activo ? Theme.of(context).colorScheme.primary : context.surfaceColors.mutedInk,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _elegir(ThemeMode modo) async {
    setState(() => _modo = modo);
    Get.changeThemeMode(modo);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefThemeMode, temaModoATexto(modo));

    await ApiClient().patch(endpointMe, body: {'theme': temaModoATexto(modo)});
  }
}
