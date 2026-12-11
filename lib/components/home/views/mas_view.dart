import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/ajustes/views/apariencia_view.dart';
import 'package:bolsillohn/components/ajustes/views/perfil_view.dart';
import 'package:bolsillohn/components/ajustes/views/privacidad_view.dart';
import 'package:bolsillohn/components/ajustes/views/seguridad_view.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/login_view.dart';
import 'package:bolsillohn/components/catalogo/views/categorias_view.dart';
import 'package:bolsillohn/components/cuentas/views/cuentas_view.dart';
import 'package:bolsillohn/components/metas/views/metas_view.dart';
import 'package:bolsillohn/components/presupuestos/views/presupuestos_view.dart';
import 'package:bolsillohn/components/recurrentes/views/recurrentes_view.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

// Menu "Mas": agrupa todo lo que no vive en la barra inferior.
class MasView extends StatelessWidget {
  const MasView({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Text('Más', style: Theme.of(context).appBarTheme.titleTextStyle),
          const SizedBox(height: 18),
          InkWell(
            onTap: () => Get.to(() => const PerfilView()),
            borderRadius: BorderRadius.circular(16),
            child: Obx(() {
              final usuario = session.user.value;
              return Row(
                children: [
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      Formatters.initials(usuario?.fullName ?? ''),
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(usuario?.fullName ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(
                          usuario?.email ?? '',
                          style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: context.surfaceColors.mutedInk),
                ],
              );
            }),
          ),
          const SizedBox(height: 20),
          TarjetaLista(hijos: [
            _opcion(context, icono: Icons.account_balance_wallet_outlined, titulo: 'Cuentas', onTap: () => Get.to(() => const CuentasView())),
            _opcion(context, icono: Icons.pie_chart_outline_rounded, titulo: 'Presupuestos', onTap: () => Get.to(() => const PresupuestosView())),
            _opcion(context, icono: Icons.savings_outlined, titulo: 'Metas de ahorro', onTap: () => Get.to(() => const MetasView())),
            _opcion(context, icono: Icons.repeat_rounded, titulo: 'Pagos recurrentes', onTap: () => Get.to(() => const RecurrentesView())),
            _opcion(context, icono: Icons.sell_outlined, titulo: 'Categorías', onTap: () => Get.to(() => const CategoriasView())),
          ]),
          const SizedBox(height: 16),
          TarjetaLista(hijos: [
            _opcion(context, icono: Icons.shield_outlined, titulo: 'Seguridad', onTap: () => Get.to(() => const SeguridadView())),
            _opcion(context, icono: Icons.dark_mode_outlined, titulo: 'Apariencia', onTap: () => Get.to(() => const AparienciaView())),
            _opcion(context, icono: Icons.lock_outline_rounded, titulo: 'Privacidad y datos', onTap: () => Get.to(() => const PrivacidadView())),
          ]),
          const SizedBox(height: 24),
          Center(
            child: TextButton.icon(
              onPressed: () => _cerrarSesion(context),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Cerrar sesión'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _opcion(
    BuildContext context, {
    required IconData icono,
    required String titulo,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.surfaceColors.soft,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icono, size: 17, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5))),
            Icon(Icons.chevron_right_rounded, color: context.surfaceColors.mutedInk),
          ],
        ),
      ),
    );
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Tendrás que volver a iniciar sesión para ver tus finanzas.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (confirmar != true) return;

    await Get.find<AuthController>().logout();
    Get.offAll(() => const LoginView());
  }
}
