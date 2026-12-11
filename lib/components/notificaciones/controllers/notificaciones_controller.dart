import 'package:get/get.dart';
import 'package:bolsillohn/components/notificaciones/models/notificacion_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

class NotificacionesController extends GetxController {
  final ApiClient _api = ApiClient();

  final RxList<NotificacionModel> items = <NotificacionModel>[].obs;
  final RxInt noLeidas = 0.obs;
  final _cargando = false.obs;
  final _cargandoMas = false.obs;
  bool get cargando => _cargando.value;
  bool get cargandoMas => _cargandoMas.value;

  int _page = 1;
  bool _hayMas = true;
  bool get hayMas => _hayMas;

  @override
  void onInit() {
    super.onInit();
    cargarInicial();
  }

  Future<void> cargarInicial() async {
    _page = 1;
    _hayMas = true;
    _cargando.value = true;
    await _cargarPagina();
    await _cargarNoLeidas();
    _cargando.value = false;
  }

  Future<void> cargarMas() async {
    if (!_hayMas || _cargandoMas.value || _cargando.value) return;
    _cargandoMas.value = true;
    _page++;
    await _cargarPagina(agregar: true);
    _cargandoMas.value = false;
  }

  Future<void> _cargarPagina({bool agregar = false}) async {
    final resultado = await _api.get(endpointNotifications, query: {'page': _page, 'page_size': 20});
    if (resultado.success && resultado.data is Map<String, dynamic>) {
      final data = resultado.data as Map<String, dynamic>;
      final lista = (data['results'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(NotificacionModel.fromJson)
          .toList();
      _hayMas = data['next'] != null;
      if (agregar) {
        items.addAll(lista);
      } else {
        items.assignAll(lista);
      }
    } else {
      _hayMas = false;
    }
  }

  Future<void> _cargarNoLeidas() async {
    final resultado = await _api.get(endpointNotificationsUnreadCount);
    if (resultado.success && resultado.data is Map<String, dynamic>) {
      noLeidas.value = (resultado.data as Map<String, dynamic>)['unread'] ?? 0;
    }
  }

  Future<void> marcarLeida(String id) async {
    final indice = items.indexWhere((n) => n.id == id);
    if (indice == -1 || items[indice].isRead) return;
    final resultado = await _api.post(endpointNotificationRead(id));
    if (resultado.success) {
      final n = items[indice];
      items[indice] = NotificacionModel(
        id: n.id,
        kind: n.kind,
        title: n.title,
        body: n.body,
        isRead: true,
        createdAt: n.createdAt,
      );
      if (noLeidas.value > 0) noLeidas.value--;
    }
  }

  Future<void> marcarTodasLeidas() async {
    final resultado = await _api.post(endpointNotificationsReadAll);
    if (resultado.success) {
      items.assignAll([
        for (final n in items)
          NotificacionModel(id: n.id, kind: n.kind, title: n.title, body: n.body, isRead: true, createdAt: n.createdAt),
      ]);
      noLeidas.value = 0;
    }
  }

  Future<void> eliminar(String id) async {
    final indice = items.indexWhere((n) => n.id == id);
    final eraNoLeida = indice != -1 && !items[indice].isRead;
    final resultado = await _api.delete(endpointNotificationDetail(id));
    if (resultado.success) {
      items.removeWhere((n) => n.id == id);
      if (eraNoLeida && noLeidas.value > 0) noLeidas.value--;
    }
  }
}
