import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/notificaciones/views/notificaciones_view.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

// Pide permiso, registra el token FCM del dispositivo en el backend
// (POST /me/devices/) y muestra un snackbar si llega una notificacion
// mientras la app esta abierta. El cierre de sesion (y por lo tanto
// desregistrar el dispositivo) lo maneja SessionController.clearSession().
class NotificationsService {
  final ApiClient _api = ApiClient();
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // Los listeners de Firebase Messaging solo se registran una vez por
  // proceso: si el usuario cierra sesion y vuelve a entrar sin matar la
  // app, inicializar() se vuelve a llamar pero no deben duplicarse.
  static bool _listenersRegistrados = false;

  Future<void> inicializar() async {
    final permiso = await _fcm.requestPermission(alert: true, badge: true, sound: true);
    if (permiso.authorizationStatus == AuthorizationStatus.denied) return;

    // Asocia este dispositivo con la cuenta que acaba de iniciar sesion,
    // sin importar si los listeners ya estaban registrados de antes.
    await _registrarToken();

    if (_listenersRegistrados) return;
    _listenersRegistrados = true;

    // ignore: deprecated_member_use
    _fcm.onTokenRefresh.listen((_) => _registrarToken());

    FirebaseMessaging.onMessage.listen((mensaje) {
      final titulo = mensaje.notification?.title;
      if (titulo == null) return;
      Get.snackbar(titulo, mensaje.notification?.body ?? '');
    });

    // El usuario toca la notificacion con la app en segundo plano.
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _abrirNotificaciones());

    // El usuario toca la notificacion con la app cerrada (arranque en frio).
    final mensajeInicial = await _fcm.getInitialMessage();
    if (mensajeInicial != null) _abrirNotificaciones();
  }

  void _abrirNotificaciones() {
    // Si para cuando se toca el push ya no hay sesion activa (o nunca
    // la hubo), no tiene sentido abrir una pantalla que necesita login.
    if (!Get.find<SessionController>().isAuthenticated) return;
    Get.to(() => const NotificacionesView());
  }

  // Se usa el getToken() clasico (no el register()/onRegistered mas nuevo)
  // porque ese devuelve un Firebase Installation ID, no el token FCM que
  // el backend guarda y usa para enviar el push.
  Future<void> _registrarToken() async {
    // ignore: deprecated_member_use
    final token = await _fcm.getToken();
    if (token == null) return;
    await _api.post(endpointMeDevices, body: {
      'token': token,
      'platform': Platform.isIOS ? 'ios' : 'android',
    });
  }
}
