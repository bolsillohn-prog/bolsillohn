import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/dashboard/controllers/dashboard_controller.dart';
import 'package:bolsillohn/components/home/controllers/nav_controller.dart';
import 'package:bolsillohn/components/notificaciones/views/notificaciones_view.dart';
import 'package:bolsillohn/components/movimientos/views/detalle_transaccion_view.dart';
import 'package:bolsillohn/components/movimientos/views/selector_cuenta_sheet.dart';
import 'package:bolsillohn/components/movimientos/views/widgets/fila_transaccion.dart';
import 'package:bolsillohn/components/presupuestos/views/presupuestos_view.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/shared/widgets/barra_progreso.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/section_title.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_destacada.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/iconos_categoria.dart';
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
                Obx(
                  () => Text(
                    'Hola, ${session.user.value?.fullName.split(' ').first ?? ''}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                Obx(
                  () => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () async {
                          await Get.to(() => const NotificacionesView());
                          controller.cargar();
                        },
                        icon: const Icon(Icons.notifications_outlined),
                      ),
                      if (controller.notificacionesNoLeidas.value > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Obx(() {
              if (controller.cargando &&
                  controller.resumenCuentas.value == null) {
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
    return Obx(() {
      final resumenCuentas = controller.resumenCuentas.value;
      final resumenReportes = controller.resumenReportes.value;
      final presupuesto = controller.presupuestoTotal.value;
      final cuentaFiltro = controller.cuentaFiltro;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (controller.cuentasFiltro.isNotEmpty) ...[
            _FilaFiltroCuenta(
              controller: controller,
              cuentaFiltro: cuentaFiltro,
              onTap: () => _elegirCuenta(context),
            ),
            const SizedBox(height: 6),
          ],
          TarjetaMontoDestacado(
            etiqueta: cuentaFiltro?.name ?? 'Saldo total',
            valor: Formatters.money(
              cuentaFiltro?.currentBalance ?? resumenCuentas?.totalBalance ?? 0,
            ),
            colorValor:
                (cuentaFiltro?.currentBalance ??
                        resumenCuentas?.totalBalance ??
                        0) <
                    0
                ? const Color(0xFFFFC2C3)
                : null,
            esquina: cuentaFiltro == null
                ? null
                : GestureDetector(
                    onTap: () => _elegirCuenta(context),
                    child: Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .18),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        IconosCategoria.icono(
                          cuentaFiltro.icon,
                          cuentaFiltro.name,
                        ),
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _estadistica(
                  context,
                  'Ingresos del mes',
                  Formatters.money(
                    resumenReportes?.income ?? 0,
                    decimals: false,
                  ),
                  AppColors.ok,
                ),
              ),
              Expanded(
                child: _estadistica(
                  context,
                  'Gastos del mes',
                  Formatters.money(
                    resumenReportes?.expense ?? 0,
                    decimals: false,
                  ),
                  null,
                ),
              ),
            ],
          ),
          if (presupuesto != null) ...[
            SectionTitle(
              titulo: 'Presupuesto del mes',
              accion: 'Ver detalle',
              onAccion: () => Get.to(() => const PresupuestosView()),
            ),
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
                                text: Formatters.money(
                                  presupuesto.spent,
                                  decimals: false,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(
                                text:
                                    ' de ${Formatters.money(presupuesto.amountLimit, decimals: false)}',
                                style: TextStyle(
                                  color: context.surfaceColors.mutedInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${presupuesto.percent.round()} %',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    BarraProgreso(
                      porcentaje: presupuesto.percent,
                      estado: presupuesto.status,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      presupuesto.remaining >= 0
                          ? 'Te quedan ${Formatters.money(presupuesto.remaining, decimals: false)} este mes'
                          : 'Superaste el límite por ${Formatters.money(presupuesto.remaining.abs(), decimals: false)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: context.surfaceColors.mutedInk,
                      ),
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
            EstadoVacio(
              icono: Icons.receipt_long_outlined,
              titulo: cuentaFiltro == null
                  ? 'Sin movimientos todavía'
                  : 'Sin movimientos en esta cuenta',
              subtitulo: cuentaFiltro == null
                  ? 'Registra tu primer gasto o ingreso con el botón +.'
                  : null,
            )
          else
            TarjetaLista(
              hijos: controller.ultimosMovimientos
                  .map(
                    (t) => FilaTransaccion(
                      transaccion: t,
                      onTap: () =>
                          Get.to(() => DetalleTransaccionView(transaccion: t)),
                    ),
                  )
                  .toList(),
            ),
        ],
      );
    });
  }

  Future<void> _elegirCuenta(BuildContext context) async {
    final seleccion = await mostrarSelectorCuenta(context);
    if (seleccion != null) controller.filtrarPorCuenta(seleccion.id);
  }

  Widget _estadistica(
    BuildContext context,
    String etiqueta,
    String valor,
    Color? color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 20, top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: TextStyle(
              fontSize: 11.5,
              color: context.surfaceColors.mutedInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            valor,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaFiltroCuenta extends StatelessWidget {
  const _FilaFiltroCuenta({
    required this.controller,
    required this.cuentaFiltro,
    required this.onTap,
  });

  final DashboardController controller;
  final CuentaModel? cuentaFiltro;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            'Cuenta',
            style: TextStyle(color: context.surfaceColors.mutedInk, fontSize: 13),
          ),
          const Spacer(),
          if (cuentaFiltro != null)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => controller.filtrarPorCuenta(null),
                child: Text(
                  'Todas',
                  style: TextStyle(color: AppColors.acento, fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Row(
              children: [
                Text(
                  cuentaFiltro?.name ?? 'Todas',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Icon(Icons.chevron_right_rounded, color: context.surfaceColors.mutedInk, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
