import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/presupuestos/controllers/presupuestos_controller.dart';
import 'package:bolsillohn/components/presupuestos/views/detalle_presupuesto_view.dart';
import 'package:bolsillohn/components/presupuestos/views/nuevo_presupuesto_view.dart';
import 'package:bolsillohn/components/presupuestos/views/widgets/fila_presupuesto.dart';
import 'package:bolsillohn/components/shared/widgets/barra_progreso.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_destacada.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

class PresupuestosView extends StatelessWidget {
  const PresupuestosView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<PresupuestosController>()
        ? Get.find<PresupuestosController>()
        : Get.put(PresupuestosController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Presupuestos'),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const NuevoPresupuestoView()),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.cargar,
          child: Obx(() {
            if (controller.cargando && controller.presupuestos.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            final total = controller.total;
            final porCategoria = controller.porCategoria;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => controller.cambiarMes(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Text(
                      Formatters.monthLabel(controller.mes.value),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      onPressed: () => controller.cambiarMes(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                if (total != null)
                  TarjetaDestacada(
                    margenSuperior: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Gastado este mes', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                        const SizedBox(height: 8),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: Formatters.money(total.spent, decimals: false),
                                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                              ),
                              TextSpan(
                                text: ' de ${Formatters.money(total.amountLimit, decimals: false)}',
                                style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        BarraProgreso(porcentaje: total.percent, estado: total.status, sobreOscuro: true),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                if (porCategoria.isEmpty && total == null)
                  const EstadoVacio(
                    icono: Icons.pie_chart_outline_rounded,
                    titulo: 'Sin presupuestos este mes',
                    subtitulo: 'Crea uno para controlar cuánto gastas por categoría.',
                  )
                else
                  TarjetaLista(
                    hijos: porCategoria
                        .map((p) => FilaPresupuesto(
                              presupuesto: p,
                              onTap: () => Get.to(() => DetallePresupuestoView(presupuesto: p)),
                            ))
                        .toList(),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
