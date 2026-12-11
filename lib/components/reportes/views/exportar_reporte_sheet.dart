import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart' show Share, XFile;
import 'package:bolsillohn/components/reportes/controllers/reportes_controller.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

Future<void> mostrarExportarReporte(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _ExportarReporteSheet(),
  );
}

class _ExportarReporteSheet extends StatefulWidget {
  const _ExportarReporteSheet();

  @override
  State<_ExportarReporteSheet> createState() => _ExportarReporteSheetState();
}

class _ExportarReporteSheetState extends State<_ExportarReporteSheet> {
  String _formato = 'csv';
  late DateTime _desde = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _hasta = DateTime.now();
  bool _exportando = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Exportar reporte', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _opcionFormato('csv', 'CSV (Excel)', 'Todos los movimientos'),
          const SizedBox(height: 10),
          _opcionFormato('pdf', 'PDF', 'Resumen con la tabla de movimientos'),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _fecha('Desde', _desde, (f) => setState(() => _desde = f))),
              const SizedBox(width: 10),
              Expanded(child: _fecha('Hasta', _hasta, (f) => setState(() => _hasta = f))),
            ],
          ),
          const SizedBox(height: 22),
          AppButton(texto: 'Descargar y compartir', cargando: _exportando, onPressed: _exportar),
        ],
      ),
    );
  }

  Widget _opcionFormato(String valor, String titulo, String subtitulo) {
    final activo = _formato == valor;
    return InkWell(
      onTap: () => setState(() => _formato = valor),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: activo ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor, width: activo ? 1.8 : 1.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(subtitulo, style: const TextStyle(fontSize: 11.5)),
                ],
              ),
            ),
            Icon(
              activo ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: activo ? Theme.of(context).colorScheme.primary : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _fecha(String etiqueta, DateTime valor, ValueChanged<DateTime> onElegir) {
    return InkWell(
      onTap: () async {
        final seleccion = await showDatePicker(
          context: context,
          initialDate: valor,
          firstDate: DateTime.now().subtract(const Duration(days: 366)),
          lastDate: DateTime.now(),
        );
        if (seleccion != null) onElegir(seleccion);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor, width: 1.3),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiqueta, style: const TextStyle(fontSize: 10.5)),
            Text(Formatters.dateShort(valor), style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Future<void> _exportar() async {
    if (_hasta.isBefore(_desde)) {
      Get.snackbar('Rango inválido', 'La fecha "hasta" no puede ser antes que "desde".');
      return;
    }
    if (_hasta.difference(_desde).inDays > 366) {
      Get.snackbar('Rango muy amplio', 'El rango máximo es de 366 días.');
      return;
    }

    setState(() => _exportando = true);
    final controller = Get.find<ReportesController>();
    final resultado = await controller.exportar(formato: _formato, desde: _desde, hasta: _hasta);
    if (!mounted) return;
    setState(() => _exportando = false);

    if (resultado.success && resultado.data != null) {
      Navigator.pop(context);
      await Share.shareXFiles([XFile(resultado.data!)], text: 'Reporte BolsilloHN');
    } else {
      final error = resultado.error;
      final mensaje = error?.code == 'rate_limited' || error?.retryAfter != null
          ? 'Demasiadas exportaciones. Espera e inténtalo de nuevo.'
          : (error?.message ?? 'No se pudo exportar el reporte.');
      Get.snackbar('No se pudo exportar', mensaje);
    }
  }
}
