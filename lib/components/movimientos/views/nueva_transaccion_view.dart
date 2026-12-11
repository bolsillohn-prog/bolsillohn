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
import 'package:bolsillohn/components/utils/miles_input_formatter.dart';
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
      _montoController.text = Formatters.montoEditable(widget.editar!.amount);
      _notaController.text = widget.editar!.note ?? '';
    } else if (widget.duplicarDe != null) {
      _controller.cargarComoDuplicado(widget.duplicarDe!);
      _montoController.text = Formatters.montoEditable(
        widget.duplicarDe!.amount,
      );
      _notaController.text = widget.duplicarDe!.note ?? '';
    } else {
      if (widget.tipoInicial != null) {
        _controller.tipoIndex.value = widget.tipoInicial!;
      }
      if (widget.cuentaInicialId != null) {
        _controller.cuentaId.value = widget.cuentaInicialId;
      }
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
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: widget.editar != null
            ? const Text('Editar movimiento')
            : Obx(
                () => Text(
                  const [
                    'Nuevo gasto',
                    'Nuevo ingreso',
                    'Transferencia',
                  ][_controller.tipoIndex.value],
                ),
              ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 140),
          children: [
            Obx(
              () => SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Gasto')),
                  ButtonSegment(value: 1, label: Text('Ingreso')),
                  ButtonSegment(value: 2, label: Text('Transferencia')),
                ],
                selected: {_controller.tipoIndex.value},
                showSelectedIcon: false,
                onSelectionChanged: (s) => _controller.cambiarTipo(s.first),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Monto',
              style: TextStyle(
                fontSize: 12,
                color: context.surfaceColors.mutedInk,
              ),
            ),
            TextField(
              controller: _montoController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [MilesInputFormatter()],
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                prefixText: 'L ',
                prefixStyle: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                ),
              ),
              onChanged: (v) => _controller.monto.value =
                  double.tryParse(v.replaceAll(',', '')) ?? 0,
            ),
            const Divider(height: 22),
            Obx(() {
              final esTransferencia = _controller.tipo == 'transfer';
              final cuentaOrigen = catalogo.cuentaPorId(
                _controller.cuentaId.value,
              );
              final cuentaDestino = catalogo.cuentaPorId(
                _controller.cuentaDestinoId.value,
              );
              final categoria = catalogo.categoriaPorId(
                _controller.categoriaId.value,
              );

              return Column(
                children: [
                  if (!esTransferencia)
                    _selRow('Categoría', categoria?.name ?? 'Elegir', () async {
                      final seleccion = await mostrarSelectorCategoria(
                        context,
                        _controller.tipo,
                      );
                      if (seleccion != null) {
                        _controller.categoriaId.value = seleccion.id;
                      }
                    }),
                  _selRow(
                    esTransferencia ? 'Desde' : 'Cuenta',
                    cuentaOrigen?.name ?? 'Elegir',
                    () async {
                      final seleccion = await mostrarSelectorCuenta(context);
                      if (seleccion != null) {
                        _controller.cuentaId.value = seleccion.id;
                      }
                    },
                  ),
                  if (esTransferencia)
                    _selRow('Hacia', cuentaDestino?.name ?? 'Elegir', () async {
                      final seleccion = await mostrarSelectorCuenta(
                        context,
                        excluirId: _controller.cuentaId.value,
                      );
                      if (seleccion != null) {
                        _controller.cuentaDestinoId.value = seleccion.id;
                      }
                    }),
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
                      if (seleccion != null) {
                        _controller.fecha.value = seleccion;
                      }
                    },
                  ),
                ],
              );
            }),
            const SizedBox(height: 14),
            TextField(
              controller: _notaController,
              maxLength: 255,
              decoration: const InputDecoration(
                hintText: 'Nota (opcional)',
                prefixIcon: Icon(Icons.edit_outlined, size: 18),
              ),
              onChanged: (v) => _controller.nota.value = v,
            ),
            Obx(() {
              if (_controller.tipo == 'transfer') {
                return const SizedBox.shrink();
              }
              return widget.editar != null
                  ? _reciboEnEdicion(context)
                  : _reciboNuevo(context);
            }),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Obx(
            () => AppButton(
              texto: widget.editar != null
                  ? 'Guardar cambios'
                  : const [
                      'Guardar gasto',
                      'Guardar ingreso',
                      'Transferir',
                    ][_controller.tipoIndex.value],
              cargando: _controller.guardando,
              onPressed: _guardar,
            ),
          ),
        ),
      ),
    );
  }

  Widget _reciboNuevo(BuildContext context) {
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
              _controller.rutaRecibo.value == null
                  ? Icons.photo_camera_outlined
                  : Icons.check_circle,
              color: Theme.of(context).colorScheme.primary,
              size: 18,
            ),
            const SizedBox(width: 10),
            Text(
              _controller.rutaRecibo.value == null
                  ? 'Adjuntar recibo'
                  : 'Recibo adjuntado',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // En edicion, la foto se sube o se quita al instante contra el endpoint
  // propio del recibo, no junto con "Guardar cambios".
  Widget _reciboEnEdicion(BuildContext context) {
    if (_controller.subiendoRecibo) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            _controller.tieneRecibo.value
                ? Icons.check_circle
                : Icons.photo_camera_outlined,
            color: Theme.of(context).colorScheme.primary,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _controller.tieneRecibo.value
                  ? 'Recibo adjuntado'
                  : 'Sin recibo adjuntado',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              final ruta = await mostrarSelectorRecibo(context);
              if (ruta == null) return;
              final resultado = await _controller.subirRecibo(ruta);
              if (!resultado.success) {
                Get.snackbar(
                  'No se pudo subir',
                  resultado.error?.message ?? 'Inténtalo de nuevo.',
                );
              }
            },
            child: Text(
              _controller.tieneRecibo.value ? 'Reemplazar' : 'Adjuntar',
            ),
          ),
          if (_controller.tieneRecibo.value)
            TextButton(
              onPressed: () async {
                final resultado = await _controller.quitarRecibo();
                if (!resultado.success) {
                  Get.snackbar(
                    'No se pudo quitar',
                    resultado.error?.message ?? 'Inténtalo de nuevo.',
                  );
                }
              },
              child: const Text('Quitar'),
            ),
        ],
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
            Expanded(
              child: Text(
                etiqueta,
                style: TextStyle(
                  color: context.surfaceColors.mutedInk,
                  fontSize: 13,
                ),
              ),
            ),
            Text(
              valor,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.surfaceColors.mutedInk,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    if (_controller.monto.value <= 0) {
      Get.snackbar('Falta el monto', 'Escribe un monto mayor a cero.');
      return;
    }
    if (_controller.cuentaId.value == null) {
      Get.snackbar(
        'Falta la cuenta',
        'Elige la cuenta del movimiento para continuar.',
      );
      return;
    }
    if (_controller.tipo == 'transfer') {
      if (_controller.cuentaDestinoId.value == null) {
        Get.snackbar(
          'Falta la cuenta destino',
          'Elige a qué cuenta vas a transferir.',
        );
        return;
      }
      if (_controller.cuentaDestinoId.value == _controller.cuentaId.value) {
        Get.snackbar(
          'Cuentas iguales',
          'Elige una cuenta destino distinta a la de origen.',
        );
        return;
      }
    } else if (_controller.categoriaId.value == null) {
      Get.snackbar('Falta la categoría', 'Elige una categoría para continuar.');
      return;
    }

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
      // Duplicar abre esta pantalla sobre el detalle del movimiento original.
      if (widget.duplicarDe != null) Get.back();
      Get.snackbar('Listo', 'Movimiento guardado.');
    } else {
      Get.snackbar(
        'No se pudo guardar',
        resultado.error?.message ?? 'Inténtalo de nuevo.',
      );
    }
  }
}
