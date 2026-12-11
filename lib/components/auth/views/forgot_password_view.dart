import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/recovery_code_view.dart';
import 'package:bolsillohn/components/home/views/home_shell.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/shared/widgets/auth_header.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/validadores.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final AuthController _controller = Get.find<AuthController>();
  final _emailController = TextEditingController();
  String? _error;
  bool _esCuentaGoogle = false;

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
                errorText: _esCuentaGoogle ? null : _error,
              ),
              if (_esCuentaGoogle) ...[
                const SizedBox(height: 10),
                Text(_error ?? '', style: const TextStyle(color: AppColors.danger, fontSize: 12.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Obx(() => OutlinedButton.icon(
                      onPressed: _controller.cargando ? null : _continuarConGoogle,
                      icon: const FaIcon(FontAwesomeIcons.google, size: 22),
                      label: const Text('Continuar con Google'),
                    )),
              ] else ...[
                const SizedBox(height: 16),
                Obx(() => AppButton(texto: 'Enviar código', cargando: _controller.cargando, onPressed: _enviar)),
              ],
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
    setState(() {
      _error = Validadores.email(_emailController.text);
      _esCuentaGoogle = false;
    });
    if (_error != null) return;

    final email = _emailController.text.trim();
    final resultado = await _controller.passwordForgot(email: email);

    if (!resultado.success && resultado.error?.code == 'google_account_no_password') {
      setState(() {
        _error = resultado.error!.message;
        _esCuentaGoogle = true;
      });
      return;
    }
    // Por seguridad el backend responde igual exista o no el correo (salvo
    // la cuenta de Google de arriba, que sí se bloquea).
    Get.to(() => RecoveryCodeView(email: email));
  }

  Future<void> _continuarConGoogle() async {
    final resultado = await _controller.loginWithGoogle();
    if (resultado == null) return;

    if (resultado.success) {
      Get.offAll(() => const HomeShell());
      return;
    }

    final error = resultado.error;
    if (error?.code == 'google_account_mismatch') {
      await GoogleSignIn.instance.signOut();
    }
    setState(() => _error = error?.message ?? 'No se pudo iniciar sesión con Google.');
  }
}
