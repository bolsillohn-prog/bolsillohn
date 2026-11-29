import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/models/user_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

// Controlador del flujo de acceso: registro, verificacion por OTP, login,
// recuperacion de contrasena y cierre de sesion.
class AuthController extends GetxController {
  final ApiClient _api = ApiClient();
  final SessionController _session = Get.find<SessionController>();

  final _cargando = false.obs;
  bool get cargando => _cargando.value;
  set cargando(bool value) => _cargando.value = value;

  // Correo que se esta verificando o recuperando, para mostrarlo enmascarado
  // y reutilizarlo entre pantallas del mismo flujo.
  String correoEnProceso = '';

  Future<ApiResult<dynamic>> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    cargando = true;
    correoEnProceso = email;
    final resultado = await _api.post(
      endpointRegister,
      auth: false,
      body: {
        'email': email,
        'password': password,
        'full_name': fullName,
        'accept_privacy': true,
      },
    );
    cargando = false;
    return resultado;
  }

  Future<ApiResult<dynamic>> verifyEmail({
    required String email,
    required String code,
  }) async {
    cargando = true;
    final resultado = await _api.post(
      endpointVerifyEmail,
      auth: false,
      body: {'email': email, 'code': code},
    );
    if (resultado.success) await _guardarSesionDesdeRespuesta(resultado.data);
    cargando = false;
    return resultado;
  }

  Future<ApiResult<dynamic>> resendOtp({required String email}) async {
    cargando = true;
    final resultado = await _api.post(
      endpointResendOtp,
      auth: false,
      body: {'email': email},
    );
    cargando = false;
    return resultado;
  }

  Future<ApiResult<dynamic>> login({
    required String email,
    required String password,
  }) async {
    cargando = true;
    correoEnProceso = email;
    final resultado = await _api.post(
      endpointLogin,
      auth: false,
      body: {'email': email, 'password': password},
    );
    if (resultado.success) await _guardarSesionDesdeRespuesta(resultado.data);
    cargando = false;
    return resultado;
  }

  Future<ApiResult<dynamic>> passwordForgot({required String email}) async {
    cargando = true;
    correoEnProceso = email;
    final resultado = await _api.post(
      endpointPasswordForgot,
      auth: false,
      body: {'email': email},
    );
    cargando = false;
    return resultado;
  }

  Future<ApiResult<dynamic>> passwordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    cargando = true;
    final resultado = await _api.post(
      endpointPasswordReset,
      auth: false,
      body: {'email': email, 'code': code, 'new_password': newPassword},
    );
    cargando = false;
    return resultado;
  }

  Future<ApiResult<dynamic>> fetchProfile() async {
    final resultado = await _api.get(endpointMe);
    if (resultado.success && resultado.data is Map<String, dynamic>) {
      _session.setUser(UserModel.fromJson(resultado.data));
    }
    return resultado;
  }

  Future<void> logout() async {
    final refresh = _session.refreshToken.value;
    if (refresh != null) {
      await _api.post(endpointLogout, body: {'refresh': refresh});
    }
    await _session.clearSession();
  }

  Future<void> _guardarSesionDesdeRespuesta(dynamic data) async {
    if (data is! Map<String, dynamic>) return;
    final access = data['access']?.toString();
    final refresh = data['refresh']?.toString();
    if (access != null && refresh != null) {
      await _session.setTokens(access: access, refresh: refresh);
    }
    final user = data['user'];
    if (user is Map<String, dynamic>) {
      _session.setUser(UserModel.fromJson(user));
    }
  }
}
