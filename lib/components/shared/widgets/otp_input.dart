import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bolsillohn/components/utils/colores.dart';

// Las 6 casillas del codigo OTP. Avanza sola al escribir, borra hacia atras
// y avisa cuando las 6 estan llenas para verificar automaticamente.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.onCompleted,
    this.conError = false,
    this.length = 6,
  });

  final ValueChanged<String> onCompleted;
  final bool conError;
  final int length;

  @override
  State<OtpInput> createState() => OtpInputState();
}

class OtpInputState extends State<OtpInput> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focos;
  late List<FocusNode> _focosTeclado;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focos = List.generate(widget.length, (_) => FocusNode());
    _focosTeclado = List.generate(widget.length, (_) => FocusNode(skipTraversal: true));
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focos) {
      f.dispose();
    }
    for (final f in _focosTeclado) {
      f.dispose();
    }
    super.dispose();
  }

  void limpiar() {
    for (final c in _controllers) {
      c.clear();
    }
    _focos.first.requestFocus();
    setState(() {});
  }

  String get _codigo => _controllers.map((c) => c.text).join();

  void _onChanged(int index, String value) {
    if (value.isNotEmpty) {
      if (index < widget.length - 1) {
        _focos[index + 1].requestFocus();
      } else {
        _focos[index].unfocus();
      }
    }
    setState(() {});
    if (_codigo.length == widget.length) {
      widget.onCompleted(_codigo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primario = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.length, (i) {
        final activo = _focos[i].hasFocus;
        final color = widget.conError
            ? AppColors.danger
            : activo
                ? primario
                : Theme.of(context).dividerColor;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SizedBox(
            width: 44,
            height: 54,
            child: KeyboardListener(
              focusNode: _focosTeclado[i],
              onKeyEvent: (event) {
                if (event is KeyDownEvent &&
                    event.logicalKey.keyLabel == 'Backspace' &&
                    _controllers[i].text.isEmpty &&
                    i > 0) {
                  _focos[i - 1].requestFocus();
                  _controllers[i - 1].clear();
                  setState(() {});
                }
              },
              child: TextField(
                controller: _controllers[i],
                focusNode: _focos[i],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: color, width: activo || widget.conError ? 1.8 : 1.3),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: color),
                  ),
                ),
                onChanged: (v) => _onChanged(i, v),
              ),
            ),
          ),
        );
      }),
    );
  }
}
