import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/ajustes/views/apariencia_view.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/login_view.dart';
import 'package:bolsillohn/components/catalogo/views/categorias_view.dart';
import 'package:bolsillohn/components/cuentas/views/cuentas_view.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/shared/widgets/app_logo.dart';
import 'package:bolsillohn/components/utils/tema.dart';

//Las opciones restantes del menu
class MasView extends StatelessWidget {
  const MasView({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Más', style: Theme.of(context).appBarTheme.titleTextStyle),
            const SizedBox(height: 18),
            Obx(() {
              final usuario = session.user.value;
              return Row(
                children: [
                  AppLogo(tamano: 46, sobreOscuro: false),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usuario?.fullName ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          usuario?.email ?? '',
                          style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 22),
            _opcion(
              context,
              icono: Icons.account_balance_wallet_outlined,
              titulo: 'Cuentas',
              onTap: () => Get.to(() => const CuentasView()),
            ),
            _opcion(
              context,
              icono: Icons.sell_outlined,
              titulo: 'Categorías',
              onTap: () => Get.to(() => const CategoriasView()),
            ),
            _opcion(
              context,
              icono: Icons.dark_mode_outlined,
              titulo: 'Apariencia',
              onTap: () => Get.to(() => const AparienciaView()),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: TextButton.icon(
                onPressed: () => _cerrarSesion(context),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Cerrar sesión'),
              ),
            ),
          ],
        ),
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
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.surfaceColors.soft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icono, size: 18, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600))),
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
