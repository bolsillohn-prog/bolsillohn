import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/new_password_view.dart';
import 'package:bolsillohn/components/shared/widgets/otp_input.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';


class RecoveryCodeView extends StatefulWidget {
  const RecoveryCodeView({super.key, required this.email});

  final String email;

  @override
  State<RecoveryCodeView> createState() => _RecoveryCodeViewState();
}

class _RecoveryCodeViewState extends State<RecoveryCodeView> {
  final AuthController _controller = Get.find<AuthController>();
  final _otpKey = GlobalKey<OtpInputState>();
  Timer? _timer;
  int _segundosRestantes = 300;
  int _segundosReenvio = 60;
  String? _error;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_segundosRestantes > 0) _segundosRestantes--;
        if (_segundosReenvio > 0) _segundosReenvio--;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
      appBar: AppBar(title: const Text('Ingresa el código')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
          child: Column(
            children: [
              Text(
                'Escribe el código que enviamos a ${Formatters.maskEmail(widget.email)}.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: muted),
              ),
              const SizedBox(height: 20),
              OtpInput(key: _otpKey, conError: _error != null, onCompleted: _continuar),
              const SizedBox(height: 14),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 12.5, fontWeight: FontWeight.w600))
              else
                Text(
                  _segundosRestantes > 0 ? 'El código vence en ${_formatoMmSs(_segundosRestantes)}' : 'El código venció.',
                  style: TextStyle(fontSize: 12.5, color: muted),
                ),
              TextButton(
                onPressed: _segundosReenvio == 0 ? _reenviar : null,
                child: Text(_segundosReenvio == 0 ? 'Reenviar código' : 'Reenviar en ${_formatoMmSs(_segundosReenvio)}'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _continuar(String codigo) async {
    final resultado = await Get.to<String>(() => NewPasswordView(email: widget.email, code: codigo));
    if (resultado == 'invalid_code' || resultado == 'code_expired') {
      setState(() {
        _error = resultado == 'code_expired'
            ? 'El código venció. Pide uno nuevo.'
            : 'El código no es válido. Pide uno nuevo.';
      });
      _otpKey.currentState?.limpiar();
    }
  }

  Future<void> _reenviar() async {
    final resultado = await _controller.passwordForgot(email: widget.email);
    if (resultado.success) {
      setState(() {
        _segundosRestantes = 300;
        _segundosReenvio = 60;
        _error = null;
      });
      _otpKey.currentState?.limpiar();
    }
  }
}
