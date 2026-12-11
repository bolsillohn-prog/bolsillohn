import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/movimientos/controllers/transacciones_controller.dart';
import 'package:bolsillohn/components/movimientos/views/detalle_transaccion_view.dart';
import 'package:bolsillohn/components/movimientos/views/widgets/fila_transaccion.dart';
import 'package:bolsillohn/components/presupuestos/controllers/presupuestos_controller.dart';
import 'package:bolsillohn/components/presupuestos/models/presupuesto_model.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/barra_progreso.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/section_title.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_destacada.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/miles_input_formatter.dart';

class DetallePresupuestoView extends StatefulWidget {
  const DetallePresupuestoView({super.key, required this.presupuesto});

  final PresupuestoModel presupuesto;

  @override
  State<DetallePresupuestoView> createState() => _DetallePresupuestoViewState();
}

class _DetallePresupuestoViewState extends State<DetallePresupuestoView> {
  late final TransaccionesController _transacciones;

  @override
  void initState() {
    super.initState();
    final p = widget.presupuesto;
    _transacciones = Get.put(
      TransaccionesController()
        ..categoriaId = p.categoryId
        ..tipo = 'expense'
        ..fechaDesde = p.periodStart
        ..fechaHasta = p.periodEnd,
      tag: 'presupuesto_${p.id}',
    );
  }

  @override
  void dispose() {
    Get.delete<TransaccionesController>(tag: 'presupuesto_${widget.presupuesto.id}');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.presupuesto;
    final categoria = Get.find<CatalogoController>().categoriaPorId(p.categoryId);

    return Scaffold(
      appBar: AppBar(title: Text(categoria?.name ?? 'Presupuesto total')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            TarjetaDestacada(
              margenSuperior: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Presupuesto mensual · ${Formatters.money(p.amountLimit, decimals: false)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Formatters.money(p.spent, decimals: false),
                    style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  BarraProgreso(porcentaje: p.percent, estado: p.status, sobreOscuro: true),
                  const SizedBox(height: 10),
                  Text(
                    p.remaining >= 0
                        ? 'Te quedan ${Formatters.money(p.remaining, decimals: false)} este mes'
                        : 'Superaste el límite por ${Formatters.money(p.remaining.abs(), decimals: false)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SectionTitle(titulo: 'Movimientos de la categoría'),
            Obx(() {
              if (_transacciones.cargando) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (_transacciones.items.isEmpty) {
                return const EstadoVacio(
                  icono: Icons.receipt_long_outlined,
                  titulo: 'Sin movimientos este mes',
                );
              }
              return TarjetaLista(
                hijos: _transacciones.items
                    .map((t) => FilaTransaccion(
                          transaccion: t,
                          onTap: () => Get.to(() => DetalleTransaccionView(transaccion: t)),
                        ))
                    .toList(),
              );
            }),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    texto: 'Eliminar',
                    kind: AppButtonKind.contorno,
                    onPressed: _confirmarEliminar,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    texto: 'Editar límite',
                    onPressed: _editarLimite,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editarLimite() async {
    final controlador = TextEditingController(text: Formatters.montoEditable(widget.presupuesto.amountLimit));
    final nuevoMonto = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar límite mensual'),
        content: TextField(
          controller: controlador,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [MilesInputFormatter()],
          decoration: const InputDecoration(prefixText: 'L '),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Get.back(result: double.tryParse(controlador.text.replaceAll(',', ''))),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (nuevoMonto == null || nuevoMonto <= 0) return;

    final resultado = await Get.find<PresupuestosController>().editar(widget.presupuesto.id, nuevoMonto);
    if (resultado.success) {
      Get.back();
      Get.snackbar('Listo', 'Límite actualizado.');
    } else {
      Get.snackbar('No se pudo actualizar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }

  Future<void> _confirmarEliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar presupuesto?'),
        content: const Text('Dejarás de recibir avisos de este límite.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmar != true) return;

    final resultado = await Get.find<PresupuestosController>().eliminar(widget.presupuesto.id);
    if (resultado.success) {
      Get.back();
      Get.snackbar('Listo', 'Presupuesto eliminado.');
    } else {
      Get.snackbar('No se pudo eliminar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
