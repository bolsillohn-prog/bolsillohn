import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/legal_doc_view.dart';
import 'package:bolsillohn/components/auth/views/verify_email_view.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/shared/widgets/auth_header.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/tema.dart';
import 'package:bolsillohn/components/utils/validadores.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final AuthController _controller = Get.find<AuthController>();

  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _errorNombre;
  String? _errorEmail;
  String? _errorPassword;
  String? _errorGeneral;
  bool _aceptaTerminos = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fuerza = Validadores.fuerzaPassword(_passwordController.text);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHeader(titulo: 'Empecemos', subtitulo: 'Te enviaremos un código para verificar tu correo.'),
              AppTextField(
                controller: _nombreController,
                label: 'Nombre',
                hint: 'Daniela Reyes',
                icono: Icons.person_outline_rounded,
                capitalizacion: TextCapitalization.words,
                errorText: _errorNombre,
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
                hint: 'Mi\$ueldo2026',
                icono: Icons.lock_outline_rounded,
                esPassword: true,
                errorText: _errorPassword,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(4, (i) {
                  final activo = fuerza * 4 > i;
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                      height: 5,
                      decoration: BoxDecoration(
                        color: activo ? AppColors.ok : context.surfaceColors.border,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _aceptaTerminos,
                    onChanged: (v) => setState(() => _aceptaTerminos = v ?? false),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk),
                          children: [
                            const TextSpan(text: 'Acepto los '),
                            TextSpan(
                              text: 'Términos',
                              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => Get.to(() => const LegalDocView(documento: 'terms', titulo: 'Términos y condiciones')),
                            ),
                            const TextSpan(text: ' y el '),
                            TextSpan(
                              text: 'Aviso de privacidad',
                              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => Get.to(() => const LegalDocView(documento: 'privacy', titulo: 'Aviso de privacidad')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_errorGeneral != null) ...[
                Text(_errorGeneral!, style: const TextStyle(color: Colors.red, fontSize: 12.5)),
                const SizedBox(height: 6),
              ],
              const SizedBox(height: 6),
              Obx(() => AppButton(
                    texto: 'Crear cuenta',
                    cargando: _controller.cargando,
                    onPressed: _aceptaTerminos ? _crearCuenta : null,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _crearCuenta() async {
    setState(() {
      _errorGeneral = null;
      _errorNombre = Validadores.nombre(_nombreController.text);
      _errorEmail = Validadores.email(_emailController.text);
      _errorPassword = Validadores.password(_passwordController.text);
    });
    if (_errorNombre != null || _errorEmail != null || _errorPassword != null) return;

    final resultado = await _controller.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _nombreController.text.trim(),
    );

    if (resultado.success) {
      Get.off(() => VerifyEmailView(email: _emailController.text.trim(), password: _passwordController.text));
    } else {
      final error = resultado.error!;
      setState(() {
        _errorEmail = error.fieldError('email') ?? _errorEmail;
        _errorPassword = error.fieldError('password') ?? _errorPassword;
        _errorGeneral = error.fieldError('email') == null && error.fieldError('password') == null
            ? error.message
            : null;
      });
    }
  }
}
