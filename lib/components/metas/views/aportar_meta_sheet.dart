import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/metas/controllers/metas_controller.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/utils/miles_input_formatter.dart';

// "Aportar a una meta": se muestra como una hoja inferior. Devuelve true si
// el aporte se guardo, para que la pantalla que la abrio refresque sus datos.
Future<bool?> mostrarAportarMeta(
  BuildContext context, {
  required String metaId,
  required String nombreMeta,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        _AportarMetaSheet(metaId: metaId, nombreMeta: nombreMeta),
  );
}

class _AportarMetaSheet extends StatefulWidget {
  const _AportarMetaSheet({required this.metaId, required this.nombreMeta});

  final String metaId;
  final String nombreMeta;

  @override
  State<_AportarMetaSheet> createState() => _AportarMetaSheetState();
}

class _AportarMetaSheetState extends State<_AportarMetaSheet> {
  final _montoController = TextEditingController();
  bool _guardando = false;

  @override
  void dispose() {
    _montoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aportar',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(widget.nombreMeta, style: const TextStyle(fontSize: 12.5)),
          const SizedBox(height: 16),
          TextField(
            controller: _montoController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [MilesInputFormatter()],
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
            decoration: const InputDecoration(
              prefixText: 'L ',
              border: InputBorder.none,
            ),
          ),
          const Divider(height: 24),
          AppButton(
            texto: 'Confirmar aporte',
            cargando: _guardando,
            onPressed: _confirmar,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmar() async {
    final monto = double.tryParse(_montoController.text.replaceAll(',', ''));
    if (monto == null || monto <= 0) {
      Get.snackbar('Monto inválido', 'Escribe un monto mayor que cero.');
      return;
    }
    setState(() => _guardando = true);
    final resultado = await Get.find<MetasController>().aportar(
      widget.metaId,
      monto: monto,
    );
    if (!mounted) return;
    setState(() => _guardando = false);

    if (resultado.success) {
      Navigator.pop(context, true);
    } else {
      Get.snackbar(
        'No se pudo aportar',
        resultado.error?.message ?? 'Inténtalo de nuevo.',
      );
    }
  }
}
