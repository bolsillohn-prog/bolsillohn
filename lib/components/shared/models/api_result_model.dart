// Forma del error que devuelve el backend (ver seccion 15 del manual):
// { "error": { "code": "...", "message": "...", "details": {...} } }
class ApiError {
  final String code;
  final String message;
  final Map<String, dynamic> details;

  ApiError({required this.code, required this.message, this.details = const {}});

  factory ApiError.fromJson(Map<String, dynamic> json) => ApiError(
        code: json['code']?.toString() ?? 'unknown_error',
        message: json['message']?.toString() ?? 'Ocurrió un error inesperado.',
        details: (json['details'] is Map)
            ? Map<String, dynamic>.from(json['details'])
            : const {},
      );

  factory ApiError.connection() => ApiError(
        code: 'no_connection',
        message: 'Revisa tu conexión a internet e inténtalo de nuevo.',
      );

  factory ApiError.unknown([String? message]) => ApiError(
        code: 'unknown_error',
        message: message ?? 'Ocurrió un error inesperado. Inténtalo de nuevo.',
      );

  int? get retryAfter {
    final value = details['retry_after'];
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  // El primer mensaje de validacion de un campo, si existe.
  String? fieldError(String field) {
    final value = details[field];
    if (value is List && value.isNotEmpty) return value.first.toString();
    if (value is String) return value;
    return null;
  }
}

class ApiResult<T> {
  final bool success;
  final int? statusCode;
  final T? data;
  final ApiError? error;

  ApiResult.ok(this.data, {this.statusCode})
      : success = true,
        error = null;

  ApiResult.fail(this.error, {this.statusCode})
      : success = false,
        data = null;
}
