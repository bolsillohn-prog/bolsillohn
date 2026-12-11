import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/views/login_view.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

Future<void> mostrarEliminarCuenta(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _EliminarCuentaSheet(),
  );
}

class _EliminarCuentaSheet extends StatefulWidget {
  const _EliminarCuentaSheet();

  @override
  State<_EliminarCuentaSheet> createState() => _EliminarCuentaSheetState();
}

class _EliminarCuentaSheetState extends State<_EliminarCuentaSheet> {
  final _confirmacionController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _eliminando = false;

  @override
  void dispose() {
    _confirmacionController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tienePassword = Get.find<SessionController>().user.value?.hasPassword ?? true;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('¿Eliminar tu cuenta?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text(
            'Se borrarán tus cuentas, movimientos, presupuestos y metas. No se puede deshacer.',
            style: TextStyle(fontSize: 12.5),
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _confirmacionController,
            label: 'Escribe ELIMINAR para confirmar',
            capitalizacion: TextCapitalization.characters,
          ),
          if (tienePassword) ...[
            const SizedBox(height: 10),
            AppTextField(controller: _passwordController, label: 'Tu contraseña', esPassword: true),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  texto: 'Cancelar',
                  kind: AppButtonKind.contorno,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  texto: 'Eliminar',
                  kind: AppButtonKind.peligro,
                  cargando: _eliminando,
                  onPressed: _eliminar,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _eliminar() async {
    final tienePassword = Get.find<SessionController>().user.value?.hasPassword ?? true;
    if (_confirmacionController.text.trim().toUpperCase() != 'ELIMINAR') {
      Get.snackbar('Falta confirmar', 'Escribe ELIMINAR para continuar.');
      return;
    }
    if (tienePassword && _passwordController.text.isEmpty) {
      Get.snackbar('Falta tu contraseña', 'Escribe tu contraseña para continuar.');
      return;
    }

    setState(() => _eliminando = true);
    final resultado = await ApiClient().delete(endpointMe, body: {
      'confirmation': 'ELIMINAR',
      if (tienePassword) 'password': _passwordController.text,
    });
    if (!mounted) return;
    setState(() => _eliminando = false);

    if (resultado.success) {
      await Get.find<SessionController>().clearSession();
      Get.offAll(() => const LoginView());
    } else {
      Get.snackbar('No se pudo eliminar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
