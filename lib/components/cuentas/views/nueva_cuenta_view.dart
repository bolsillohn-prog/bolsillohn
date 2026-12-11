import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/cuentas/controllers/cuentas_controller.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/utils/miles_input_formatter.dart';

class NuevaCuentaView extends StatefulWidget {
  const NuevaCuentaView({super.key});

  @override
  State<NuevaCuentaView> createState() => _NuevaCuentaViewState();
}

class _NuevaCuentaViewState extends State<NuevaCuentaView> {
  static const _tipos = ['cash', 'bank', 'card', 'savings'];
  static const _etiquetas = ['Efectivo', 'Banco', 'Tarjeta', 'Ahorro'];

  int _tipoIndex = 0;
  bool _incluirEnTotal = true;
  bool _guardando = false;
  final _nombreController = TextEditingController();
  final _saldoController = TextEditingController(text: '0.00');

  @override
  void dispose() {
    _nombreController.dispose();
    _saldoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva cuenta')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            const Text('Tipo', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: List.generate(
                _etiquetas.length,
                (i) => ButtonSegment(value: i, label: Text(_etiquetas[i])),
              ),
              selected: {_tipoIndex},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _tipoIndex = s.first),
            ),
            const SizedBox(height: 16),
            AppTextField(controller: _nombreController, label: 'Nombre', hint: 'Ej. Banpaís cheques'),
            const SizedBox(height: 14),
            AppTextField(
              controller: _saldoController,
              label: 'Saldo inicial',
              hint: 'L 0.00',
              teclado: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [MilesInputFormatter()],
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _incluirEnTotal,
              onChanged: (v) => setState(() => _incluirEnTotal = v),
              title: const Text('Incluir en el saldo total', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
            ),
            const SizedBox(height: 20),
            AppButton(texto: 'Crear cuenta', cargando: _guardando, onPressed: _crear),
          ],
        ),
      ),
    );
  }

  Future<void> _crear() async {
    final nombre = _nombreController.text.trim();
    if (nombre.isEmpty) {
      Get.snackbar('Falta el nombre', 'Escribe un nombre para la cuenta.');
      return;
    }
    final saldo = double.tryParse(_saldoController.text.replaceAll(',', '')) ?? 0;

    setState(() => _guardando = true);
    final controller = Get.isRegistered<CuentasController>()
        ? Get.find<CuentasController>()
        : Get.put(CuentasController());
    final resultado = await controller.crearCuenta(
      name: nombre,
      type: _tipos[_tipoIndex],
      initialBalance: saldo,
      includeInTotal: _incluirEnTotal,
    );
    setState(() => _guardando = false);

    if (resultado.success) {
      final cuenta = resultado.data is Map<String, dynamic> ? CuentaModel.fromJson(resultado.data) : null;
      Get.back(result: cuenta);
      Get.snackbar('Listo', 'Cuenta creada.');
    } else {
      Get.snackbar('No se pudo crear', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
