import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/recovery_code_view.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/shared/widgets/auth_header.dart';
import 'package:bolsillohn/components/utils/validadores.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final AuthController _controller = Get.find<AuthController>();
  final _emailController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar contraseña')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: .12),
                child: Icon(Icons.vpn_key_outlined, color: Theme.of(context).colorScheme.primary, size: 28),
              ),
              const SizedBox(height: 16),
              const AuthHeader(
                titulo: '¿Olvidaste tu contraseña?',
                subtitulo: 'Escribe tu correo y te enviaremos un código para crear una nueva.',
              ),
              AppTextField(
                controller: _emailController,
                label: 'Correo',
                hint: 'daniela@correo.com',
                icono: Icons.mail_outline_rounded,
                teclado: TextInputType.emailAddress,
                errorText: _error,
              ),
              const SizedBox(height: 16),
              Obx(() => AppButton(texto: 'Enviar código', cargando: _controller.cargando, onPressed: _enviar)),
              const SizedBox(height: 14),
              Center(
                child: TextButton(onPressed: () => Get.back(), child: const Text('Volver a iniciar sesión')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _enviar() async {
    setState(() => _error = Validadores.email(_emailController.text));
    if (_error != null) return;

    final email = _emailController.text.trim();
    await _controller.passwordForgot(email: email);
    // Por seguridad el backend responde igual exista o no el correo.
    Get.to(() => RecoveryCodeView(email: email));
  }
}
