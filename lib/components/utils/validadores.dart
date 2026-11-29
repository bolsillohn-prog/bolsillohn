class Validadores {
  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Escribe tu correo';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(v)) return 'El correo no es válido';
    return null;
  }

  static String? nombre(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Escribe tu nombre';
    if (v.length < 3) return 'El nombre es muy corto';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Escribe tu contraseña';
    if (v.length < 8) return 'Mínimo 8 caracteres';
    if (RegExp(r'^[0-9]+$').hasMatch(v)) return 'No puede ser solo números';
    return null;
  }

  static String? confirmarPassword(String? value, String original) {
    if (value != original) return 'Las contraseñas no coinciden';
    return null;
  }

  static String? requerido(String? value, [String mensaje = 'Campo requerido']) {
    if ((value ?? '').trim().isEmpty) return mensaje;
    return null;
  }

  // Devuelve 0.0 .. 1.0 para dibujar el medidor de fortaleza de la contraseña.
  static double fuerzaPassword(String value) {
    var puntos = 0;
    if (value.length >= 8) puntos++;
    if (RegExp(r'[A-Z]').hasMatch(value)) puntos++;
    if (RegExp(r'[0-9]').hasMatch(value)) puntos++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(value)) puntos++;
    return puntos / 4;
  }
}
