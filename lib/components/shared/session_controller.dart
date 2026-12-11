import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:bolsillohn/components/auth/models/user_model.dart';
import 'package:bolsillohn/components/shared/secure_storage_service.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

// Guarda la sesion de la persona (tokens + perfil) en memoria y en el
// almacenamiento seguro del telefono. El resto de la app consulta aqui
// si hay sesion activa y cualquier controlador puede pedir que se renueve.
class SessionController extends GetxController {
  final _storage = SecureStorageService();

  final Rxn<String> accessToken = Rxn<String>();
  final Rxn<String> refreshToken = Rxn<String>();
  final Rxn<UserModel> user = Rxn<UserModel>();
  final RxBool sessionReady = false.obs;

  bool get isAuthenticated => accessToken.value != null;

  Future<void> restoreSession() async {
    accessToken.value = await _storage.readAccessToken();
    refreshToken.value = await _storage.readRefreshToken();
    sessionReady.value = true;
  }

  Future<void> setTokens({
    required String access,
    required String refresh,
  }) async {
    accessToken.value = access;
    refreshToken.value = refresh;
    await _storage.saveTokens(access: access, refresh: refresh);
  }

  void setUser(UserModel u) => user.value = u;

  Future<void> clearSession() async {
    await _eliminarTokenPush();
    accessToken.value = null;
    refreshToken.value = null;
    user.value = null;
    await _storage.clear();
  }

  // Avisa al backend que este dispositivo deje de recibir push. Usa http
  // directo (no ApiClient) por la misma razon que refreshAccessToken.
  Future<void> _eliminarTokenPush() async {
    final token = accessToken.value;
    if (token == null) return;
    try {
      await http.delete(
        Uri.https(hostApi, endpointMeDevices),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
    } catch (_) {}
  }

  // Cambia el refresh token actual por uno nuevo. Se usa directamente con
  // http (sin pasar por ApiClient) para evitar una dependencia circular con
  // el manejo de 401 de ApiClient.
  Future<bool> refreshAccessToken() async {
    final currentRefresh = refreshToken.value;
    if (currentRefresh == null) return false;

    try {
      final uri = Uri.https(hostApi, endpointTokenRefresh);
      final response = await http.post(
        uri,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'refresh': currentRefresh}),
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body) as Map<String, dynamic>;
        final newAccess = body['access']?.toString();
        final newRefresh = body['refresh']?.toString();
        if (newAccess != null && newRefresh != null) {
          await setTokens(access: newAccess, refresh: newRefresh);
          return true;
        }
      }
    } catch (_) {}

    await clearSession();
    return false;
  }
}
