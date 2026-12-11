import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/password_updated_view.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/shared/widgets/auth_header.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/validadores.dart';

class NewPasswordView extends StatefulWidget {
  const NewPasswordView({super.key, required this.email, required this.code});

  final String email;
  final String code;

  @override
  State<NewPasswordView> createState() => _NewPasswordViewState();
}

class _NewPasswordViewState extends State<NewPasswordView> {
  final AuthController _controller = Get.find<AuthController>();
  final _passwordController = TextEditingController();
  final _confirmarController = TextEditingController();
  String? _errorGeneral;
  String? _errorPassword;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final password = _passwordController.text;
    final requisitos = [
      ('Mínimo 8 caracteres', password.length >= 8),
      ('Una letra mayúscula', RegExp(r'[A-Z]').hasMatch(password)),
      ('Un número', RegExp(r'[0-9]').hasMatch(password)),
      ('Un símbolo', RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(password)),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva contraseña')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHeader(titulo: 'Crea tu nueva contraseña', subtitulo: 'Debe ser distinta a las anteriores.'),
              AppTextField(
                controller: _passwordController,
                label: 'Nueva contraseña',
                hint: '••••••••••',
                icono: Icons.lock_outline_rounded,
                esPassword: true,
                errorText: _errorPassword,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 6),
              AppTextField(
                controller: _confirmarController,
                label: 'Confirmar contraseña',
                hint: '••••••••••',
                icono: Icons.lock_outline_rounded,
                esPassword: true,
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: requisitos
                        .map((r) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                children: [
                                  Icon(
                                    r.$2 ? Icons.check_rounded : Icons.close_rounded,
                                    size: 16,
                                    color: r.$2 ? AppColors.ok : Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(r.$1, style: const TextStyle(fontSize: 12.5)),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ),
              if (_errorGeneral != null) ...[
                const SizedBox(height: 10),
                Text(_errorGeneral!, style: const TextStyle(color: AppColors.danger, fontSize: 12.5)),
              ],
              const SizedBox(height: 16),
              Obx(() => AppButton(texto: 'Guardar contraseña', cargando: _controller.cargando, onPressed: _guardar)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    setState(() {
      _errorGeneral = null;
      _errorPassword = null;
    });
    final error = Validadores.password(_passwordController.text) ??
        Validadores.confirmarPassword(_confirmarController.text, _passwordController.text);
    if (error != null) {
      setState(() => _errorGeneral = error);
      return;
    }

    final resultado = await _controller.passwordReset(
      email: widget.email,
      code: widget.code,
      newPassword: _passwordController.text,
    );

    if (resultado.success) {
      Get.off(() => const PasswordUpdatedView());
      return;
    }

    final apiError = resultado.error!;
    final codigo = apiError.code;
    if (codigo == 'invalid_code' || codigo == 'code_expired') {
      Get.back(result: codigo);
      return;
    }
    final errorCampo = apiError.fieldError('new_password');
    setState(() {
      if (errorCampo != null) {
        _errorPassword = errorCampo;
      } else {
        _errorGeneral = apiError.message;
      }
    });
  }
}
