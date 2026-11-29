import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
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
            onPressed: () => _ajustarSaldo(context),
            icon: const Icon(Icons.edit_outlined),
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
                    texto: 'Ajustar saldo',
                    kind: AppButtonKind.contorno,
                    icono: Icons.edit_outlined,
                    onPressed: () => _ajustarSaldo(context),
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
                          categoria: Get.find<CatalogoController>().categoriaPorId(t.categoryId),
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

  Future<void> _ajustarSaldo(BuildContext context) async {
    final controller = TextEditingController(text: cuenta.initialBalance.toStringAsFixed(2));
    final nuevoSaldo = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajustar saldo inicial'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(prefixText: 'L '),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Get.back(result: double.tryParse(controller.text)),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (nuevoSaldo == null) return;

    final cuentasController = Get.isRegistered<CuentasController>()
        ? Get.find<CuentasController>()
        : Get.put(CuentasController());
    final resultado = await cuentasController.ajustarSaldoInicial(cuenta.id, nuevoSaldo);
    if (resultado.success) {
      Get.snackbar('Listo', 'Saldo actualizado.');
    } else {
      Get.snackbar('No se pudo actualizar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
