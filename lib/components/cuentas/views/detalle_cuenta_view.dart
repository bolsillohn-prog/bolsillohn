import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/cuentas/controllers/cuentas_controller.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/movimientos/controllers/transacciones_controller.dart';
import 'package:bolsillohn/components/movimientos/views/detalle_transaccion_view.dart';
import 'package:bolsillohn/components/movimientos/views/nueva_transaccion_view.dart';
import 'package:bolsillohn/components/movimientos/views/widgets/fila_transaccion.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/section_title.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_destacada.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/miles_input_formatter.dart';

class DetalleCuentaView extends StatefulWidget {
  const DetalleCuentaView({super.key, required this.cuenta});

  final CuentaModel cuenta;

  @override
  State<DetalleCuentaView> createState() => _DetalleCuentaViewState();
}

class _DetalleCuentaViewState extends State<DetalleCuentaView> {
  late final TransaccionesController _transacciones;

  CuentaModel get cuenta => widget.cuenta;

  @override
  void initState() {
    super.initState();
    _transacciones = Get.put(
      TransaccionesController(cuentaFija: cuenta.id),
      tag: 'cuenta_${cuenta.id}',
    );
  }

  @override
  void dispose() {
    Get.delete<TransaccionesController>(tag: 'cuenta_${cuenta.id}');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transacciones = _transacciones;

    return Scaffold(
      appBar: AppBar(
        title: Text(cuenta.name),
        actions: [
          IconButton(
            onPressed: () => _editarCuenta(context),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (valor) {
              if (valor == 'archivar') _confirmarArchivar();
              if (valor == 'eliminar') _confirmarEliminar();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'archivar', child: Text('Archivar cuenta')),
              PopupMenuItem(value: 'eliminar', child: Text('Eliminar cuenta')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            TarjetaMontoDestacado(
              etiqueta: CuentaModel.etiquetaTipo(cuenta.type),
              valor: Formatters.money(cuenta.currentBalance),
              colorValor: cuenta.currentBalance < 0 ? const Color(0xFFFFC2C3) : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    texto: 'Transferir',
                    kind: AppButtonKind.contorno,
                    icono: Icons.swap_horiz_rounded,
                    onPressed: () => Get.to(() => NuevaTransaccionView(tipoInicial: 2, cuentaInicialId: cuenta.id)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    texto: 'Editar cuenta',
                    kind: AppButtonKind.contorno,
                    icono: Icons.edit_outlined,
                    onPressed: () => _editarCuenta(context),
                  ),
                ),
              ],
            ),
            const SectionTitle(titulo: 'Movimientos'),
            Obx(() {
              if (transacciones.cargando) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (transacciones.items.isEmpty) {
                return const EstadoVacio(
                  icono: Icons.receipt_long_outlined,
                  titulo: 'Sin movimientos en esta cuenta',
                );
              }
              return TarjetaLista(
                hijos: transacciones.items
                    .map((t) => FilaTransaccion(
                          transaccion: t,
                          onTap: () => Get.to(() => DetalleTransaccionView(transaccion: t)),
                        ))
                    .toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _editarCuenta(BuildContext context) async {
    final nombreController = TextEditingController(text: cuenta.name);
    final saldoController = TextEditingController(text: Formatters.montoEditable(cuenta.initialBalance));
    var incluirEnTotal = cuenta.includeInTotal;

    final guardar = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Editar cuenta'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: saldoController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [MilesInputFormatter()],
                decoration: const InputDecoration(labelText: 'Saldo inicial', prefixText: 'L '),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: incluirEnTotal,
                onChanged: (v) => setState(() => incluirEnTotal = v),
                title: const Text('Incluir en el saldo total', style: TextStyle(fontSize: 13.5)),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
            TextButton(onPressed: () => Get.back(result: true), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    if (guardar != true) return;

    final nombre = nombreController.text.trim();
    final saldo = double.tryParse(saldoController.text.replaceAll(',', ''));
    if (nombre.isEmpty || saldo == null) {
      Get.snackbar('Datos inválidos', 'Revisa el nombre y el saldo.');
      return;
    }

    final cuentasController = Get.isRegistered<CuentasController>()
        ? Get.find<CuentasController>()
        : Get.put(CuentasController());
    final resultado = await cuentasController.editarCuenta(
      cuenta.id,
      nombre: nombre,
      saldoInicial: saldo,
      incluirEnTotal: incluirEnTotal,
    );
    if (resultado.success) {
      Get.snackbar('Listo', 'Cuenta actualizada.');
    } else {
      Get.snackbar('No se pudo actualizar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }

  Future<void> _confirmarArchivar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Archivar esta cuenta?'),
        content: const Text(
          'Se ocultará de la lista principal, del saldo total y de los selectores. '
          'No se pierden sus movimientos y puedes reactivarla cuando quieras desde Cuentas.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Archivar')),
        ],
      ),
    );
    if (confirmar != true) return;

    final cuentasController = Get.isRegistered<CuentasController>()
        ? Get.find<CuentasController>()
        : Get.put(CuentasController());
    final resultado = await cuentasController.archivarCuenta(cuenta.id);
    if (resultado.success) {
      Get.back();
      Get.snackbar('Listo', 'Cuenta archivada.');
    } else {
      Get.snackbar('No se pudo archivar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }

  Future<void> _confirmarEliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar esta cuenta?'),
        content: const Text(
          'Se eliminará la cuenta junto con sus movimientos. Esta acción no se puede deshacer.\n\n'
          'Si solo quieres dejar de usarla pero conservar su historial, mejor archívala.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmar != true) return;

    final cuentasController = Get.isRegistered<CuentasController>()
        ? Get.find<CuentasController>()
        : Get.put(CuentasController());
    final resultado = await cuentasController.eliminarCuenta(cuenta.id);
    if (resultado.success) {
      Get.back();
      Get.snackbar('Listo', 'Cuenta eliminada.');
    } else {
      Get.snackbar('No se pudo eliminar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
