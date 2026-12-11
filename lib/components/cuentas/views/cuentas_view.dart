import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/cuentas/controllers/cuentas_controller.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/cuentas/views/detalle_cuenta_view.dart';
import 'package:bolsillohn/components/cuentas/views/nueva_cuenta_view.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_destacada.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class CuentasView extends StatelessWidget {
  const CuentasView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<CuentasController>()
        ? Get.find<CuentasController>()
        : Get.put(CuentasController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis cuentas'),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const NuevaCuentaView()),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.cargar,
          child: Obx(() {
            if (controller.cargando && controller.cuentas.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            final activas = controller.cuentas.where((c) => !c.isArchived).toList();
            final archivadas = controller.cuentas.where((c) => c.isArchived).toList();
            if (activas.isEmpty && archivadas.isEmpty) {
              return const EstadoVacio(
                icono: Icons.account_balance_wallet_outlined,
                titulo: 'Aún no tienes cuentas',
                subtitulo: 'Crea tu primera cuenta para empezar a registrar movimientos.',
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                TarjetaMontoDestacado(
                  etiqueta: 'Saldo total',
                  valor: Formatters.money(controller.resumen.value?.totalBalance ?? 0),
                  colorValor: (controller.resumen.value?.totalBalance ?? 0) < 0 ? const Color(0xFFFFC2C3) : null,
                ),
                if (activas.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  TarjetaLista(
                    hijos: activas
                        .map((c) => InkWell(
                              onTap: () => Get.to(() => DetalleCuentaView(cuenta: c)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                child: Row(
                                  children: [
                                    CategoryBadge(icono: c.icon, colorHex: c.color),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                          Text(
                                            CuentaModel.etiquetaTipo(c.type),
                                            style: TextStyle(fontSize: 12, color: context.surfaceColors.mutedInk),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      Formatters.money(c.currentBalance),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: c.currentBalance < 0 ? AppColors.danger : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
                if (archivadas.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Cuentas archivadas',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: context.surfaceColors.mutedInk),
                  ),
                  const SizedBox(height: 8),
                  TarjetaLista(
                    hijos: archivadas
                        .map((c) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              child: Row(
                                children: [
                                  CategoryBadge(icono: c.icon, colorHex: c.color),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final resultado = await controller.desarchivarCuenta(c.id);
                                      if (!resultado.success) {
                                        Get.snackbar('No se pudo reactivar', resultado.error?.message ?? 'Inténtalo de nuevo.');
                                      }
                                    },
                                    child: const Text('Reactivar'),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ],
            );
          }),
        ),
      ),
    );
  }
}
