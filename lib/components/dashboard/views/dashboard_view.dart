import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/dashboard/controllers/dashboard_controller.dart';
import 'package:bolsillohn/components/home/controllers/nav_controller.dart';
import 'package:bolsillohn/components/movimientos/views/widgets/fila_transaccion.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/shared/widgets/barra_progreso.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/section_title.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_destacada.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  DashboardController get _controller => Get.isRegistered<DashboardController>()
      ? Get.find<DashboardController>()
      : Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final session = Get.find<SessionController>();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: controller.cargar,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() => Text(
                      'Hola, ${session.user.value?.fullName.split(' ').first ?? ''}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                    )),
                Obx(() => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          onPressed: () => Get.snackbar('Notificaciones', 'Disponible en la próxima entrega.'),
                          icon: const Icon(Icons.notifications_outlined),
                        ),
                        if (controller.notificacionesNoLeidas.value > 0)
                          Positioned(
                            right: 6,
                            top: 6,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                            ),
                          ),
                      ],
                    )),
              ],
            ),
            const SizedBox(height: 6),
            Obx(() {
              if (controller.cargando && controller.resumenCuentas.value == null) {
                return const Skeletonizer(
                  enabled: true,
                  child: SizedBox(height: 220),
                );
              }
              return _ContenidoInicio(controller: controller);
            }),
          ],
        ),
      ),
    );
  }
}

class _ContenidoInicio extends StatelessWidget {
  const _ContenidoInicio({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    final resumenCuentas = controller.resumenCuentas.value;
    final resumenReportes = controller.resumenReportes.value;
    final presupuesto = controller.presupuestoTotal.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TarjetaMontoDestacado(
          etiqueta: 'Saldo total',
          valor: Formatters.money(resumenCuentas?.totalBalance ?? 0),
          colorValor: (resumenCuentas?.totalBalance ?? 0) < 0 ? const Color(0xFFFFC2C3) : null,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _estadistica(
                context,
                'Ingresos del mes',
                Formatters.money(resumenReportes?.income ?? 0, decimals: false),
                AppColors.ok,
              ),
            ),
            Expanded(
              child: _estadistica(
                context,
                'Gastos del mes',
                Formatters.money(resumenReportes?.expense ?? 0, decimals: false),
                null,
              ),
            ),
          ],
        ),
        if (presupuesto != null) ...[
          const SectionTitle(titulo: 'Presupuesto del mes'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: Formatters.money(presupuesto.spent, decimals: false),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(
                              text: ' de ${Formatters.money(presupuesto.amountLimit, decimals: false)}',
                              style: TextStyle(color: context.surfaceColors.mutedInk),
                            ),
                          ],
                        ),
                      ),
                      Text('${presupuesto.percent.round()} %', style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  BarraProgreso(porcentaje: presupuesto.percent, estado: presupuesto.status),
                  const SizedBox(height: 10),
                  Text(
                    presupuesto.remaining >= 0
                        ? 'Te quedan ${Formatters.money(presupuesto.remaining, decimals: false)} este mes'
                        : 'Superaste el límite por ${Formatters.money(presupuesto.remaining.abs(), decimals: false)}',
                    style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk),
                  ),
                ],
              ),
            ),
          ),
        ],
        SectionTitle(
          titulo: 'Últimos movimientos',
          accion: 'Ver todos',
          onAccion: () => Get.find<NavController>().cambiarPestana(1),
        ),
        if (controller.ultimosMovimientos.isEmpty)
          const EstadoVacio(
            icono: Icons.receipt_long_outlined,
            titulo: 'Sin movimientos todavía',
            subtitulo: 'Registra tu primer gasto o ingreso con el botón +.',
          )
        else
          TarjetaLista(
            hijos: controller.ultimosMovimientos
                .map((t) => FilaTransaccion(
                      transaccion: t,
                      categoria: Get.find<CatalogoController>().categoriaPorId(t.categoryId),
                    ))
                .toList(),
          ),
      ],
    );
  }

  Widget _estadistica(BuildContext context, String etiqueta, String valor, Color? color) {
    return Padding(
      padding: const EdgeInsets.only(right: 20, top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: TextStyle(fontSize: 11.5, color: context.surfaceColors.mutedInk)),
          const SizedBox(height: 4),
          Text(
            valor,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.3, color: color),
          ),
        ],
      ),
    );
  }
}
