import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/email_verified_view.dart';
import 'package:bolsillohn/components/auth/views/login_view.dart';
import 'package:bolsillohn/components/shared/widgets/otp_input.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

// Verificar correo (OTP) + Codigo incorrecto: son la misma pantalla, solo
// cambia el estado de error.
class VerifyEmailView extends StatefulWidget {
  const VerifyEmailView({
    super.key,
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  State<VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends State<VerifyEmailView> {
  final AuthController _controller = Get.find<AuthController>();
  final _otpKey = GlobalKey<OtpInputState>();

  Timer? _timer;
  int _segundosRestantes = 300;
  int _segundosReenvio = 0;
  int _intentosRestantes = 5;
  String? _error;
  bool _verificando = false;
  bool _bloqueado = false;

  @override
  void initState() {
    super.initState();
    _iniciarTemporizador();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _iniciarTemporizador() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_segundosRestantes > 0) _segundosRestantes--;
        if (_segundosReenvio > 0) _segundosReenvio--;
      });
    });
  }

  String _formatoMmSs(int segundos) {
    final m = (segundos ~/ 60).toString().padLeft(2, '0');
    final s = (segundos % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.surfaceColors.mutedInk;

    return Scaffold(
      appBar: AppBar(title: const Text('Verifica tu correo')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor:
                    (_error != null
                            ? AppColors.danger
                            : Theme.of(context).colorScheme.primary)
                        .withValues(alpha: .12),
                child: Icon(
                  _error != null
                      ? Icons.close_rounded
                      : Icons.mail_outline_rounded,
                  color: _error != null
                      ? AppColors.danger
                      : Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Enviamos un código de 6 dígitos a',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: muted),
              ),
              Text(
                Formatters.maskEmail(widget.email),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 22),
              IgnorePointer(
                ignoring: _verificando || _bloqueado,
                child: OtpInput(
                  key: _otpKey,
                  conError: _error != null,
                  onCompleted: _verificar,
                ),
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                Text(
                  _segundosRestantes > 0
                      ? 'El código vence en ${_formatoMmSs(_segundosRestantes)}'
                      : 'El código venció. Pide uno nuevo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: muted),
                ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: _segundosReenvio == 0 ? _reenviar : null,
                child: Text(
                  _segundosReenvio == 0
                      ? 'Reenviar código'
                      : 'Reenviar en ${_formatoMmSs(_segundosReenvio)}',
                ),
              ),
              Text(
                '¿No llegó? Si ya tenías cuenta, te enviamos un correo explicando cómo entrar.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: muted),
              ),
              if (_error != null) ...[
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => Get.offAll(() => const LoginView()),
                  child: const Text('Iniciar sesión'),
                ),
              ],
              if (_verificando) const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _verificar(String codigo) async {
    setState(() {
      _verificando = true;
      _error = null;
    });

    final resultado = await _controller.verifyEmail(
      email: widget.email,
      code: codigo,
      password: widget.password,
    );

    if (resultado.success) {
      Get.off(() => const EmailVerifiedView());
      return;
    }

    final error = resultado.error!;
    setState(() {
      _verificando = false;
      switch (error.code) {
        case 'invalid_code':
          _intentosRestantes = (_intentosRestantes - 1).clamp(0, 5);
          _error = _intentosRestantes > 0
              ? 'Código incorrecto. Te quedan $_intentosRestantes intentos.'
              : 'Agotaste los intentos. Pide un código nuevo.';
          _bloqueado = _intentosRestantes == 0;
          break;
        case 'code_expired':
          _error = 'El código venció. Pide uno nuevo.';
          _bloqueado = true;
          break;
        case 'too_many_attempts':
          _error = 'Agotaste los intentos. Pide un código nuevo.';
          _bloqueado = true;
          break;
        default:
          _error = error.message;
      }
    });
    _otpKey.currentState?.limpiar();
  }

  Future<void> _reenviar() async {
    final resultado = await _controller.resendOtp(email: widget.email);
    if (resultado.success) {
      setState(() {
        _segundosRestantes = 300;
        _segundosReenvio = 60;
        _intentosRestantes = 5;
        _error = null;
        _bloqueado = false;
      });
      _otpKey.currentState?.limpiar();
    } else {
      Get.snackbar(
        'No se pudo reenviar',
        resultado.error?.message ?? 'Inténtalo de nuevo.',
      );
    }
  }
}
