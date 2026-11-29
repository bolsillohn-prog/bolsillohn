import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

enum _Metodo { get_, post, patch, delete }

// Cliente HTTP unico para toda la app: agrega el host, el token de sesion,
// decodifica el sobre de error del backend y renueva el access token una
// vez si una peticion responde 401 (ver seccion 4 del manual).
class ApiClient {
  final SessionController _session = Get.find<SessionController>();

  Future<ApiResult<dynamic>> get(
    String endpoint, {
    Map<String, dynamic>? query,
    bool auth = true,
  }) => _send(_Metodo.get_, endpoint, query: query, auth: auth);

  Future<ApiResult<dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) => _send(_Metodo.post, endpoint, body: body, auth: auth);

  Future<ApiResult<dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) => _send(_Metodo.patch, endpoint, body: body, auth: auth);

  Future<ApiResult<dynamic>> delete(
    String endpoint, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) => _send(_Metodo.delete, endpoint, body: body, auth: auth);

  // Para endpoints que reciben una foto (multipart/form-data).
  Future<ApiResult<dynamic>> postMultipart(
    String endpoint, {
    required String filePath,
    required String fileField,
    Map<String, String> fields = const {},
  }) async {
    final conexion = await Connectivity().checkConnectivity();
    if (conexion.contains(ConnectivityResult.none)) {
      return ApiResult.fail(ApiError.connection());
    }

    try {
      final uri = Uri.https(hostApi, endpoint);
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(_headers(auth: true, json: false));
      request.fields.addAll(fields);
      request.files.add(await http.MultipartFile.fromPath(fileField, filePath));

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      return _procesarRespuesta(response);
    } on SocketException {
      return ApiResult.fail(ApiError.connection());
    } catch (e) {
      return ApiResult.fail(ApiError.unknown(e.toString()));
    }
  }

  Map<String, String> _headers({required bool auth, bool json = true}) {
    final headers = <String, String>{'Accept': 'application/json'};
    if (json) headers['Content-Type'] = 'application/json';
    if (auth && _session.accessToken.value != null) {
      headers['Authorization'] = 'Bearer ${_session.accessToken.value}';
    }
    return headers;
  }

  Future<ApiResult<dynamic>> _send(
    _Metodo metodo,
    String endpoint, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
    required bool auth,
    bool esReintento = false,
  }) async {
    final conexion = await Connectivity().checkConnectivity();
    if (conexion.contains(ConnectivityResult.none)) {
      return ApiResult.fail(ApiError.connection());
    }

    try {
      final queryStrings = query?.map((k, v) => MapEntry(k, v.toString()));
      final uri = Uri.https(hostApi, endpoint, queryStrings);
      final headers = _headers(auth: auth);
      final payload = body != null ? json.encode(body) : null;

      http.Response response;
      switch (metodo) {
        case _Metodo.get_:
          response = await http.get(uri, headers: headers);
          break;
        case _Metodo.post:
          response = await http.post(uri, headers: headers, body: payload);
          break;
        case _Metodo.patch:
          response = await http.patch(uri, headers: headers, body: payload);
          break;
        case _Metodo.delete:
          response = await http.delete(uri, headers: headers, body: payload);
          break;
      }

      if (response.statusCode == 401 && auth && !esReintento) {
        final renovado = await _session.refreshAccessToken();
        if (renovado) {
          return await _send(
            metodo,
            endpoint,
            query: query,
            body: body,
            auth: auth,
            esReintento: true,
          );
        }
      }

      return _procesarRespuesta(response);
    } on SocketException {
      return ApiResult.fail(ApiError.connection());
    } catch (e) {
      return ApiResult.fail(ApiError.unknown(e.toString()));
    }
  }

  ApiResult<dynamic> _procesarRespuesta(http.Response response) {
    final exitoso = response.statusCode >= 200 && response.statusCode < 300;

    dynamic cuerpo;
    if (response.body.isNotEmpty) {
      try {
        cuerpo = json.decode(response.body);
      } catch (_) {
        cuerpo = null;
      }
    }

    if (exitoso) {
      return ApiResult.ok(cuerpo, statusCode: response.statusCode);
    }

    if (cuerpo is Map<String, dynamic> && cuerpo['error'] is Map) {
      return ApiResult.fail(
        ApiError.fromJson(Map<String, dynamic>.from(cuerpo['error'])),
        statusCode: response.statusCode,
      );
    }

    return ApiResult.fail(
      ApiError.unknown('El servidor respondió con un error (${response.statusCode}).'),
      statusCode: response.statusCode,
    );
  }
}
