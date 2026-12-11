import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Campo de texto con etiqueta, icono y pista de error, como el "field" de
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icono,
    this.esPassword = false,
    this.teclado = TextInputType.text,
    this.errorText,
    this.soloLectura = false,
    this.hintTexto,
    this.onChanged,
    this.maxLength,
    this.maxLines = 1,
    this.capitalizacion = TextCapitalization.none,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icono;
  final bool esPassword;
  final TextInputType teclado;
  final String? errorText;
  final bool soloLectura;
  final String? hintTexto;
  final ValueChanged<String>? onChanged;
  final int? maxLength;
  final int maxLines;
  final TextCapitalization capitalizacion;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _oculto = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, top: 4),
          child: Text(
            widget.label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
          ),
        ),
        TextField(
          controller: widget.controller,
          obscureText: widget.esPassword && _oculto,
          keyboardType: widget.teclado,
          readOnly: widget.soloLectura,
          maxLength: widget.maxLength,
          maxLines: widget.maxLines,
          textCapitalization: widget.capitalizacion,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            counterText: '',
            hintText: widget.hint,
            prefixIcon: widget.icono != null ? Icon(widget.icono, size: 20) : null,
            suffixIcon: widget.esPassword
                ? IconButton(
                    icon: Icon(_oculto ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _oculto = !_oculto),
                  )
                : null,
            errorText: widget.errorText,
          ),
        ),
        if (widget.hintTexto != null && widget.errorText == null)
          Padding(
            padding: const EdgeInsets.only(top: 5, left: 4),
            child: Text(
              widget.hintTexto!,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ),
      ],
    );
  }
}
