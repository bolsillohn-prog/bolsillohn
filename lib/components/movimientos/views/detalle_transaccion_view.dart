import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/dashboard/controllers/dashboard_controller.dart';
import 'package:bolsillohn/components/movimientos/controllers/transacciones_controller.dart';
import 'package:bolsillohn/components/movimientos/models/transaccion_model.dart';
import 'package:bolsillohn/components/movimientos/views/nueva_transaccion_view.dart';
import 'package:bolsillohn/components/movimientos/views/recibo_view.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_destacada.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

class DetalleTransaccionView extends StatefulWidget {
  const DetalleTransaccionView({super.key, required this.transaccion});

  final TransaccionModel transaccion;

  @override
  State<DetalleTransaccionView> createState() => _DetalleTransaccionViewState();
}

class _DetalleTransaccionViewState extends State<DetalleTransaccionView> {
  late TransaccionModel _transaccion;

  @override
  void initState() {
    super.initState();
    _transaccion = widget.transaccion;
    _refrescarDetalle();
  }

  // El listado no siempre trae el estado del recibo: se vuelve a pedir el
  // detalle completo (GET /transactions/{id}/) al abrir la pantalla.
  Future<void> _refrescarDetalle() async {
    final resultado = await ApiClient().get(endpointTransactionDetail(_transaccion.id));
    if (mounted && resultado.success && resultado.data is Map<String, dynamic>) {
      setState(() => _transaccion = TransaccionModel.fromJson(resultado.data));
    }
  }

  @override
  Widget build(BuildContext context) {
    final transaccion = _transaccion;
    final catalogo = Get.find<CatalogoController>();
    final categoria = catalogo.categoriaPorId(transaccion.categoryId);
    final cuenta = catalogo.cuentaPorId(transaccion.accountId);
    final cuentaDestino = catalogo.cuentaPorId(transaccion.toAccountId);

    final colorMonto = transaccion.esIngreso ? AppColors.ok : Colors.white;
    final signo = transaccion.esIngreso ? '+' : (transaccion.esGasto ? '−' : '');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => NuevaTransaccionView(editar: transaccion)),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            TarjetaDestacada(
              child: Column(
                children: [
                  transaccion.esTransferencia
                      ? const CategoryBadge(icono: 'swap', colorHex: '#64748B', tamano: 56)
                      : CategoryBadge(icono: categoria?.icon, colorHex: categoria?.color, nombre: categoria?.name, tamano: 56),
                  const SizedBox(height: 12),
                  Text(
                    transaccion.esTransferencia ? 'Transferencia' : (categoria?.name ?? 'Sin categoría'),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$signo${Formatters.money(transaccion.amount)}',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.6, color: colorMonto),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TarjetaLista(hijos: [
              _fila('Categoría', transaccion.esTransferencia ? '—' : (categoria?.name ?? 'Sin categoría')),
              _fila(transaccion.esTransferencia ? 'Desde' : 'Cuenta', cuenta?.name ?? '—'),
              if (transaccion.esTransferencia) _fila('Hacia', cuentaDestino?.name ?? '—'),
              _fila('Fecha', Formatters.dateMedium(transaccion.date)),
              if (transaccion.note != null && transaccion.note!.isNotEmpty) _fila('Nota', transaccion.note!),
            ]),
            SeccionRecibo(transaccionId: transaccion.id),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  texto: 'Eliminar',
                  kind: AppButtonKind.contorno,
                  onPressed: () => _confirmarEliminar(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  texto: 'Duplicar',
                  kind: AppButtonKind.secundario,
                  onPressed: () => Get.to(() => NuevaTransaccionView(duplicarDe: transaccion)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(child: Text(etiqueta, style: const TextStyle(fontSize: 12.5))),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminar(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar movimiento?'),
        content: const Text('El saldo de la cuenta se ajustará de nuevo.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmar != true) return;

    final controller = Get.isRegistered<TransaccionesController>()
        ? Get.find<TransaccionesController>()
        : TransaccionesController();
    final resultado = await controller.eliminar(_transaccion.id);
    if (resultado.success) {
      if (Get.isRegistered<DashboardController>()) Get.find<DashboardController>().cargar();
      Get.find<CatalogoController>().cargarCuentas();
      Get.back();
      Get.snackbar('Listo', 'Movimiento eliminado.');
    } else {
      Get.snackbar('No se pudo eliminar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
