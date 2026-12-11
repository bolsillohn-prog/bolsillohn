import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart' show Share, XFile;
import 'package:bolsillohn/components/ajustes/views/eliminar_cuenta_sheet.dart';
import 'package:bolsillohn/components/auth/views/legal_doc_view.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class PrivacidadView extends StatefulWidget {
  const PrivacidadView({super.key});

  @override
  State<PrivacidadView> createState() => _PrivacidadViewState();
}

class _PrivacidadViewState extends State<PrivacidadView> {
  bool _exportando = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacidad y datos')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            Text(
              'Tus movimientos son privados: el equipo de BolsilloHN no puede verlos.',
              style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk),
            ),
            const SizedBox(height: 18),
            _opcion(
              icono: Icons.download_outlined,
              titulo: 'Exportar mis datos',
              cargando: _exportando,
              onTap: _exportarDatos,
            ),
            _opcion(
              icono: Icons.description_outlined,
              titulo: 'Aviso de privacidad',
              onTap: () => Get.to(() => const LegalDocView(documento: 'privacy', titulo: 'Aviso de privacidad')),
            ),
            _opcion(
              icono: Icons.description_outlined,
              titulo: 'Términos y condiciones',
              onTap: () => Get.to(() => const LegalDocView(documento: 'terms', titulo: 'Términos y condiciones')),
            ),
            const SizedBox(height: 28),
            AppButton(
              texto: 'Eliminar mi cuenta',
              kind: AppButtonKind.peligro,
              onPressed: () => mostrarEliminarCuenta(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _opcion({required IconData icono, required String titulo, required VoidCallback onTap, bool cargando = false}) {
    return InkWell(
      onTap: cargando ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icono, size: 20),
            const SizedBox(width: 14),
            Expanded(child: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600))),
            if (cargando)
              const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            else
              const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }

  Future<void> _exportarDatos() async {
    setState(() => _exportando = true);
    final resultado = await ApiClient().get(endpointMeExport);
    setState(() => _exportando = false);

    if (!resultado.success || resultado.data == null) {
      Get.snackbar('No se pudo exportar', resultado.error?.message ?? 'Inténtalo de nuevo.');
      return;
    }

    try {
      final carpeta = await getTemporaryDirectory();
      final archivo = File('${carpeta.path}/mis_datos_bolsillohn.json');
      await archivo.writeAsString(const JsonEncoder.withIndent('  ').convert(resultado.data));
      await Share.shareXFiles([XFile(archivo.path)], text: 'Mis datos de BolsilloHN');
    } catch (_) {
      Get.snackbar('No se pudo exportar', 'Inténtalo de nuevo.');
    }
  }
}
