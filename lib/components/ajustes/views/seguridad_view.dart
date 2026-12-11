import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/login_view.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class SeguridadView extends StatefulWidget {
  const SeguridadView({super.key});

  @override
  State<SeguridadView> createState() => _SeguridadViewState();
}

class _SeguridadViewState extends State<SeguridadView> {
  final _actualController = TextEditingController();
  final _nuevaController = TextEditingController();
  final _confirmarController = TextEditingController();
  bool _guardando = false;
  String? _errorActual;
  String? _errorNueva;

  @override
  void dispose() {
    _actualController.dispose();
    _nuevaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = Get.find<SessionController>().user.value;
    final tienePassword = usuario?.hasPassword ?? true;

    return Scaffold(
      appBar: AppBar(title: const Text('Seguridad')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            if (tienePassword) ...[
              const Text('Cambiar contraseña', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 10),
              AppTextField(
                controller: _actualController,
                label: 'Contraseña actual',
                esPassword: true,
                errorText: _errorActual,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: _nuevaController,
                label: 'Nueva contraseña',
                esPassword: true,
                errorText: _errorNueva,
              ),
              const SizedBox(height: 10),
              AppTextField(controller: _confirmarController, label: 'Confirmar nueva contraseña', esPassword: true),
              const SizedBox(height: 16),
              AppButton(texto: 'Cambiar contraseña', cargando: _guardando, onPressed: _cambiarPassword),
              const SizedBox(height: 28),
            ],
            const Divider(),
            const SizedBox(height: 10),
            const Text('Sesiones', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 6),
            Text(
              'Si crees que alguien más entró a tu cuenta, puedes cerrar la sesión en todos tus dispositivos de inmediato.',
              style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk),
            ),
            const SizedBox(height: 14),
            AppButton(
              texto: 'Cerrar sesión en todos los dispositivos',
              kind: AppButtonKind.contorno,
              onPressed: _cerrarTodo,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _cambiarPassword() async {
    setState(() {
      _errorActual = null;
      _errorNueva = null;
    });
    if (_actualController.text.isEmpty || _nuevaController.text.isEmpty) {
      Get.snackbar('Faltan datos', 'Escribe tu contraseña actual y la nueva.');
      return;
    }
    if (_nuevaController.text != _confirmarController.text) {
      Get.snackbar('No coinciden', 'La nueva contraseña y su confirmación deben ser iguales.');
      return;
    }

    setState(() => _guardando = true);
    final resultado = await Get.find<AuthController>().passwordChange(
      currentPassword: _actualController.text,
      newPassword: _nuevaController.text,
    );
    setState(() => _guardando = false);

    if (resultado.success) {
      _actualController.clear();
      _nuevaController.clear();
      _confirmarController.clear();
      Get.snackbar('Listo', 'Tu contraseña se actualizó.');
      return;
    }

    final error = resultado.error;
    final errorActual = error?.fieldError('current_password');
    final errorNueva = error?.fieldError('new_password');
    if (errorActual != null || errorNueva != null) {
      setState(() {
        _errorActual = errorActual;
        _errorNueva = errorNueva;
      });
    } else {
      Get.snackbar('No se pudo cambiar', error?.message ?? 'Revisa tu contraseña actual.');
    }
  }

  Future<void> _cerrarTodo() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cerrar todas las sesiones?'),
        content: const Text('Se cerrará la sesión en este y en todos tus demás dispositivos.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Cerrar sesiones')),
        ],
      ),
    );
    if (confirmar != true) return;

    await Get.find<AuthController>().logoutAll();
    Get.offAll(() => const LoginView());
  }
}
