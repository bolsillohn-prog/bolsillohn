import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/dashboard/controllers/dashboard_controller.dart';
import 'package:bolsillohn/components/movimientos/controllers/nueva_transaccion_controller.dart';
import 'package:bolsillohn/components/movimientos/controllers/transacciones_controller.dart';
import 'package:bolsillohn/components/movimientos/models/transaccion_model.dart';
import 'package:bolsillohn/components/movimientos/views/selector_categoria_sheet.dart';
import 'package:bolsillohn/components/movimientos/views/selector_cuenta_sheet.dart';
import 'package:bolsillohn/components/movimientos/views/selector_recibo_sheet.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class NuevaTransaccionView extends StatefulWidget {
  const NuevaTransaccionView({
    super.key,
    this.editar,
    this.duplicarDe,
    this.tipoInicial,
    this.cuentaInicialId,
  });

  final TransaccionModel? editar;
  final TransaccionModel? duplicarDe;
  final int? tipoInicial;
  final String? cuentaInicialId;

  @override
  State<NuevaTransaccionView> createState() => _NuevaTransaccionViewState();
}

class _NuevaTransaccionViewState extends State<NuevaTransaccionView> {
  final NuevaTransaccionController _controller = NuevaTransaccionController();
  final _notaController = TextEditingController();
  final _montoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.editar != null) {
      _controller.cargarDesde(widget.editar!);
      _montoController.text = widget.editar!.amount.toStringAsFixed(2);
      _notaController.text = widget.editar!.note ?? '';
    } else if (widget.duplicarDe != null) {
      _controller.cargarComoDuplicado(widget.duplicarDe!);
      _montoController.text = widget.duplicarDe!.amount.toStringAsFixed(2);
      _notaController.text = widget.duplicarDe!.note ?? '';
    } else {
      if (widget.tipoInicial != null) _controller.tipoIndex.value = widget.tipoInicial!;
      if (widget.cuentaInicialId != null) _controller.cuentaId.value = widget.cuentaInicialId;
    }
  }

  @override
  void dispose() {
    _notaController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = Get.find<CatalogoController>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18)),
        title: widget.editar != null
            ? const Text('Editar movimiento')
            : Obx(() => Text(const ['Nuevo gasto', 'Nuevo ingreso', 'Transferencia'][_controller.tipoIndex.value])),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 140),
          children: [
            Obx(() => SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Gasto')),
                    ButtonSegment(value: 1, label: Text('Ingreso')),
                    ButtonSegment(value: 2, label: Text('Transferencia')),
                  ],
                  selected: {_controller.tipoIndex.value},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => _controller.cambiarTipo(s.first),
                )),
            const SizedBox(height: 22),
            Text(
              'Monto',
              style: TextStyle(fontSize: 12, color: context.surfaceColors.mutedInk),
            ),
            TextField(
              controller: _montoController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -1),
              decoration: const InputDecoration(
                border: InputBorder.none,
                prefixText: 'L ',
                prefixStyle: TextStyle(fontSize: 38, fontWeight: FontWeight.w800),
              ),
              onChanged: (v) => _controller.monto.value = double.tryParse(v) ?? 0,
            ),
            const Divider(height: 22),
            Obx(() {
              final esTransferencia = _controller.tipo == 'transfer';
              final cuentaOrigen = catalogo.cuentaPorId(_controller.cuentaId.value);
              final cuentaDestino = catalogo.cuentaPorId(_controller.cuentaDestinoId.value);
              final categoria = catalogo.categoriaPorId(_controller.categoriaId.value);

              return Column(
                children: [
                  if (!esTransferencia)
                    _selRow(
                      'Categoría',
                      categoria?.name ?? 'Elegir',
                      () async {
                        final seleccion = await mostrarSelectorCategoria(context, _controller.tipo);
                        if (seleccion != null) _controller.categoriaId.value = seleccion.id;
                      },
                    ),
                  _selRow(
                    esTransferencia ? 'Desde' : 'Cuenta',
                    cuentaOrigen?.name ?? 'Elegir',
                    () async {
                      final seleccion = await mostrarSelectorCuenta(context);
                      if (seleccion != null) _controller.cuentaId.value = seleccion.id;
                    },
                  ),
                  if (esTransferencia)
                    _selRow(
                      'Hacia',
                      cuentaDestino?.name ?? 'Elegir',
                      () async {
                        final seleccion = await mostrarSelectorCuenta(context, excluirId: _controller.cuentaId.value);
                        if (seleccion != null) _controller.cuentaDestinoId.value = seleccion.id;
                      },
                    ),
                  _selRow(
                    'Fecha',
                    Formatters.dateShort(_controller.fecha.value),
                    () async {
                      final seleccion = await showDatePicker(
                        context: context,
                        initialDate: _controller.fecha.value,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 1)),
                      );
                      if (seleccion != null) _controller.fecha.value = seleccion;
                    },
                  ),
                ],
              );
            }),
            const SizedBox(height: 14),
            TextField(
              controller: _notaController,
              maxLength: 255,
              decoration: const InputDecoration(hintText: 'Nota (opcional)', prefixIcon: Icon(Icons.edit_outlined, size: 18)),
              onChanged: (v) => _controller.nota.value = v,
            ),
            Obx(() {
              if (_controller.tipo == 'transfer' || widget.editar != null) return const SizedBox.shrink();
              return InkWell(
                onTap: () async {
                  final ruta = await mostrarSelectorRecibo(context);
                  if (ruta != null) _controller.rutaRecibo.value = ruta;
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        _controller.rutaRecibo.value == null ? Icons.photo_camera_outlined : Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _controller.rutaRecibo.value == null ? 'Adjuntar recibo' : 'Recibo adjuntado',
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Obx(() => AppButton(
                texto: widget.editar != null
                    ? 'Guardar cambios'
                    : const ['Guardar gasto', 'Guardar ingreso', 'Transferir'][_controller.tipoIndex.value],
                cargando: _controller.guardando,
                onPressed: _puedeGuardar() ? _guardar : null,
              )),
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
            Expanded(child: Text(etiqueta, style: TextStyle(color: context.surfaceColors.mutedInk, fontSize: 13))),
            Text(valor, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Icon(Icons.chevron_right_rounded, color: context.surfaceColors.mutedInk, size: 20),
          ],
        ),
      ),
    );
  }

  bool _puedeGuardar() {
    if (_controller.monto.value <= 0) return false;
    if (_controller.cuentaId.value == null) return false;
    if (_controller.tipo == 'transfer') {
      return _controller.cuentaDestinoId.value != null &&
          _controller.cuentaDestinoId.value != _controller.cuentaId.value;
    }
    return _controller.categoriaId.value != null;
  }

  Future<void> _guardar() async {
    final resultado = await _controller.guardar();
    if (resultado.success) {
      if (Get.isRegistered<TransaccionesController>()) {
        Get.find<TransaccionesController>().cargarInicial();
      }
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().cargar();
      }
      Get.find<CatalogoController>().cargarCuentas();
      Get.back();
      Get.snackbar('Listo', 'Movimiento guardado.');
    } else {
      Get.snackbar('No se pudo guardar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
