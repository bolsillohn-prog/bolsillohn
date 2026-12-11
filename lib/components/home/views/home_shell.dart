import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/dashboard/views/dashboard_view.dart';
import 'package:bolsillohn/components/home/controllers/nav_controller.dart';
import 'package:bolsillohn/components/home/views/barra_navegacion.dart';
import 'package:bolsillohn/components/home/views/mas_view.dart';
import 'package:bolsillohn/components/movimientos/views/movimientos_view.dart';
import 'package:bolsillohn/components/movimientos/views/nueva_transaccion_view.dart';
import 'package:bolsillohn/components/reportes/views/reportes_view.dart';
import 'package:bolsillohn/components/shared/notifications_service.dart';

// Contenedor principal despues de iniciar sesion
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final NavController _nav = Get.put(NavController());

  @override
  void initState() {
    super.initState();
    final catalogo = Get.put(CatalogoController(), permanent: true);
    catalogo.cargarTodo();
    NotificationsService().inicializar();
  }

  static const _vistas = [
    DashboardView(),
    MovimientosView(),
    ReportesView(),
    MasView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Obx(() => _vistas[_nav.pestanaActual.value]),
      bottomNavigationBar: Obx(
        () => BarraNavegacion(
          indiceActual: _nav.pestanaActual.value,
          onTap: _nav.cambiarPestana,
          onAgregar: () => Get.to(() => const NuevaTransaccionView()),
        ),
      ),
    );
  }
}
