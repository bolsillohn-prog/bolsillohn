import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/catalogo/models/categoria_model.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/movimientos/views/selector_categoria_sheet.dart';
import 'package:bolsillohn/components/movimientos/views/selector_cuenta_sheet.dart';
import 'package:bolsillohn/components/recurrentes/controllers/recurrentes_controller.dart';
import 'package:bolsillohn/components/recurrentes/models/pago_recurrente_model.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/miles_input_formatter.dart';

class NuevoPagoRecurrenteView extends StatefulWidget {
  const NuevoPagoRecurrenteView({super.key, this.editar});

  final PagoRecurrenteModel? editar;

  @override
  State<NuevoPagoRecurrenteView> createState() => _NuevoPagoRecurrenteViewState();
}

class _NuevoPagoRecurrenteViewState extends State<NuevoPagoRecurrenteView> {
  static const _frecuencias = ['weekly', 'biweekly', 'monthly', 'quarterly', 'yearly'];

  final _nombreController = TextEditingController();
  final _montoController = TextEditingController();
  int _tipoIndex = 0; // 0 gasto, 1 ingreso
  CuentaModel? _cuenta;
  CategoriaModel? _categoria;
  int _frecuenciaIndex = 2; // monthly
  DateTime _fechaInicio = DateTime.now();
  int _diasAntes = 2;
  bool _autoRegistrar = false;
  bool _guardando = false;

  bool get _esEdicion => widget.editar != null;

  @override
  void initState() {
    super.initState();
    final p = widget.editar;
    if (p != null) {
      _nombreController.text = p.name;
      _montoController.text = Formatters.montoEditable(p.amount);
      _tipoIndex = p.type == 'income' ? 1 : 0;
      _cuenta = Get.find<CatalogoController>().cuentaPorId(p.accountId);
      _categoria = Get.find<CatalogoController>().categoriaPorId(p.categoryId);
      _frecuenciaIndex = _frecuencias.indexOf(p.frequency).clamp(0, _frecuencias.length - 1);
      _fechaInicio = p.nextDueDate ?? DateTime.now();
      _diasAntes = p.remindDaysBefore;
      _autoRegistrar = p.autoRegister;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_esEdicion ? 'Editar recurrente' : 'Nuevo recurrente')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            AppTextField(controller: _nombreController, label: 'Nombre', hint: 'Ej. Internet Tigo'),
            const SizedBox(height: 14),
            AppTextField(
              controller: _montoController,
              label: 'Monto',
              hint: 'L 0.00',
              teclado: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [MilesInputFormatter()],
            ),
            if (!_esEdicion) ...[
              const SizedBox(height: 16),
              const Text('Tipo', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Gasto')),
                  ButtonSegment(value: 1, label: Text('Ingreso')),
                ],
                selected: {_tipoIndex},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() {
                  _tipoIndex = s.first;
                  _categoria = null;
                }),
              ),
              const SizedBox(height: 16),
            ],
            _selRow('Categoría', _categoria?.name ?? 'Elegir', () async {
              final seleccion = await mostrarSelectorCategoria(context, _tipoIndex == 1 ? 'income' : 'expense');
              if (seleccion != null) setState(() => _categoria = seleccion);
            }),
            _selRow('Cuenta', _cuenta?.name ?? 'Elegir', () async {
              final seleccion = await mostrarSelectorCuenta(context);
              if (seleccion != null) setState(() => _cuenta = seleccion);
            }),
            const SizedBox(height: 10),
            const Text('Frecuencia', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_frecuencias.length, (i) {
                final activo = i == _frecuenciaIndex;
                return ChoiceChip(
                  label: Text(PagoRecurrenteModel.etiquetasFrecuencia[_frecuencias[i]]!),
                  selected: activo,
                  onSelected: (_) => setState(() => _frecuenciaIndex = i),
                );
              }),
            ),
            const SizedBox(height: 10),
            _selRow('Fecha de inicio', Formatters.dateMedium(_fechaInicio), () async {
              final seleccion = await showDatePicker(
                context: context,
                initialDate: _fechaInicio,
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
              );
              if (seleccion != null) setState(() => _fechaInicio = seleccion);
            }),
            const SizedBox(height: 10),
            _selRow('Recordarme', '$_diasAntes día(s) antes', () async {
              final seleccion = await showDialog<int>(
                context: context,
                builder: (context) => SimpleDialog(
                  title: const Text('Días antes de avisar'),
                  children: [0, 1, 2, 3, 5, 7, 15, 30]
                      .map((d) => SimpleDialogOption(onPressed: () => Get.back(result: d), child: Text('$d día(s)')))
                      .toList(),
                ),
              );
              if (seleccion != null) setState(() => _diasAntes = seleccion);
            }),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _autoRegistrar,
              onChanged: (v) => setState(() => _autoRegistrar = v),
              title: const Text('Registrar automáticamente', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
              subtitle: const Text('El servidor lo registra solo cada día a las 6:00 a. m.', style: TextStyle(fontSize: 11.5)),
            ),
            const SizedBox(height: 16),
            AppButton(texto: _esEdicion ? 'Guardar cambios' : 'Guardar', cargando: _guardando, onPressed: _guardar),
          ],
        ),
      ),
    );
  }

  Widget _selRow(String etiqueta, String valor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Expanded(child: Text(etiqueta, style: const TextStyle(fontSize: 13))),
            Text(valor, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    final monto = double.tryParse(_montoController.text.replaceAll(',', ''));
    if (nombre.isEmpty) {
      Get.snackbar('Falta el nombre', 'Escribe un nombre.');
      return;
    }
    if (monto == null || monto <= 0) {
      Get.snackbar('Monto inválido', 'Escribe un monto mayor que cero.');
      return;
    }

    final controller = Get.isRegistered<RecurrentesController>()
        ? Get.find<RecurrentesController>()
        : Get.put(RecurrentesController());

    if (_cuenta == null || _categoria == null) {
      Get.snackbar('Faltan datos', 'Elige la categoría y la cuenta.');
      return;
    }

    setState(() => _guardando = true);
    final resultado = _esEdicion
        ? await controller.editar(
            widget.editar!.id,
            nombre: nombre,
            monto: monto,
            cuentaId: _cuenta!.id,
            categoriaId: _categoria!.id,
            frecuencia: _frecuencias[_frecuenciaIndex],
            fechaInicio: _fechaInicio,
            diasAntes: _diasAntes,
            autoRegistrar: _autoRegistrar,
          )
        : await controller.crear(
            nombre: nombre,
            tipo: _tipoIndex == 1 ? 'income' : 'expense',
            monto: monto,
            cuentaId: _cuenta!.id,
            categoriaId: _categoria!.id,
            frecuencia: _frecuencias[_frecuenciaIndex],
            fechaInicio: _fechaInicio,
            diasAntes: _diasAntes,
            autoRegistrar: _autoRegistrar,
          );
    setState(() => _guardando = false);

    if (resultado.success) {
      Get.back();
      Get.snackbar('Listo', _esEdicion ? 'Cambios guardados.' : 'Pago recurrente creado.');
    } else {
      Get.snackbar('No se pudo guardar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
