import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/forgot_password_view.dart';
import 'package:bolsillohn/components/auth/views/register_view.dart';
import 'package:bolsillohn/components/auth/views/verify_email_view.dart';
import 'package:bolsillohn/components/home/views/home_shell.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_logo.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/shared/widgets/auth_header.dart';
import 'package:bolsillohn/components/utils/tema.dart';
import 'package:bolsillohn/components/utils/validadores.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController _controller = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController(), permanent: true);

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorGeneral;
  String? _errorEmail;
  String? _errorPassword;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AppLogo(tamano: 96)),
              const SizedBox(height: 18),
              const AuthHeader(titulo: 'Hola de nuevo', subtitulo: 'Entra para ver tus finanzas.'),
              Obx(() => OutlinedButton.icon(
                    onPressed: _controller.cargando ? null : _entrarConGoogle,
                    icon: const FaIcon(
                      FontAwesomeIcons.google,
                      size: 26,
                    ),
                    label: const Text('Continuar con Google'),
                  )),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Divider(color: context.surfaceColors.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('o con tu correo', style: TextStyle(fontSize: 11.5, color: context.surfaceColors.mutedInk)),
                  ),
                  Expanded(child: Divider(color: context.surfaceColors.border)),
                ],
              ),
              const SizedBox(height: 6),
              AppTextField(
                controller: _emailController,
                label: 'Correo',
                hint: 'daniela@correo.com',
                icono: Icons.mail_outline_rounded,
                teclado: TextInputType.emailAddress,
                errorText: _errorEmail,
              ),
              const SizedBox(height: 6),
              AppTextField(
                controller: _passwordController,
                label: 'Contraseña',
                hint: '••••••••••',
                icono: Icons.lock_outline_rounded,
                esPassword: true,
                errorText: _errorPassword,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.to(() => const ForgotPasswordView()),
                  child: const Text('¿Olvidaste tu contraseña?'),
                ),
              ),
              if (_errorGeneral != null) ...[
                const SizedBox(height: 6),
                Text(_errorGeneral!, style: const TextStyle(color: Colors.red, fontSize: 12.5)),
              ],
              const SizedBox(height: 10),
              Obx(() => AppButton(
                    texto: 'Iniciar sesión',
                    cargando: _controller.cargando,
                    onPressed: _iniciarSesion,
                  )),
              const SizedBox(height: 18),
              Center(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk),
                    children: [
                      const TextSpan(text: '¿No tienes cuenta? '),
                      TextSpan(
                        text: 'Crea una',
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
                        recognizer: TapGestureRecognizer()..onTap = () => Get.to(() => const RegisterView()),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _entrarConGoogle() async {
    if (_controller.cargando) return;
    final resultado = await _controller.loginWithGoogle();
    if (resultado == null) return; // el usuario cerró el selector de cuenta

    if (resultado.success) {
      Get.offAll(() => const HomeShell());
      return;
    }

    final error = resultado.error;
    if (error?.code == 'google_account_mismatch') {
      await GoogleSignIn.instance.signOut();
    }
    setState(() => _errorGeneral = error?.message ?? 'No se pudo iniciar sesión con Google.');
  }

  Future<void> _iniciarSesion() async {
    setState(() {
      _errorGeneral = null;
      _errorEmail = Validadores.email(_emailController.text);
      _errorPassword = Validadores.requerido(_passwordController.text, 'Escribe tu contraseña');
    });
    if (_errorEmail != null || _errorPassword != null) return;

    final resultado = await _controller.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (resultado.success) {
      Get.offAll(() => const HomeShell());
      return;
    }

    final error = resultado.error!;
    switch (error.code) {
      case 'email_not_verified':
        Get.to(() => VerifyEmailView(email: _emailController.text.trim(), password: _passwordController.text));
        break;
      case 'account_locked':
        final minutos = ((error.retryAfter ?? 900) / 60).ceil();
        setState(() => _errorGeneral = 'Demasiados intentos. Vuelve a intentar en $minutos minutos.');
        break;
      case 'invalid_credentials':
        setState(() => _errorGeneral = 'Correo o contraseña incorrectos.');
        break;
      case 'google_account_no_password':
        // Mensaje ya viene en español, destacando "Continuar con Google".
        setState(() => _errorGeneral = error.message);
        break;
      default:
        setState(() => _errorGeneral = error.message);
    }
  }
}
