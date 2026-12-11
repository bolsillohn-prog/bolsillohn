import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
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
    required String password,
  }) async {
    cargando = true;
    final resultado = await _api.post(
      endpointVerifyEmail,
      auth: false,
      body: {'email': email, 'code': code, 'password': password},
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

  // null = el usuario cerró el selector de cuenta de Google sin elegir
  // ninguna; no es un error que haya que mostrar.
  Future<ApiResult<dynamic>?> loginWithGoogle() async {
    cargando = true;
    GoogleSignInAccount cuenta;
    try {
      cuenta = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      cargando = false;
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      return ApiResult.fail(ApiError.unknown('No se pudo iniciar sesión con Google.'));
    }

    final idToken = cuenta.authentication.idToken;
    if (idToken == null) {
      cargando = false;
      return ApiResult.fail(ApiError.unknown('Google no devolvió un token válido.'));
    }

    final resultado = await _api.post(
      endpointGoogle,
      auth: false,
      body: {'id_token': idToken, 'accept_privacy': true},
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

  Future<ApiResult<dynamic>> passwordChange({
    required String currentPassword,
    required String newPassword,
  }) async {
    cargando = true;
    final resultado = await _api.post(endpointPasswordChange, body: {
      'current_password': currentPassword,
      'new_password': newPassword,
    });
    cargando = false;
    return resultado;
  }

  Future<ApiResult<dynamic>> actualizarPerfil({String? fullName, int? cutoffDay}) async {
    final resultado = await _api.patch(endpointMe, body: {
      if (fullName != null) 'full_name': fullName,
      if (cutoffDay != null) 'cutoff_day': cutoffDay,
    });
    if (resultado.success && resultado.data is Map<String, dynamic>) {
      _session.setUser(UserModel.fromJson(resultado.data));
    }
    return resultado;
  }

  Future<void> logoutAll() async {
    await _api.post(endpointLogoutAll);
    await _session.clearSession();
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
