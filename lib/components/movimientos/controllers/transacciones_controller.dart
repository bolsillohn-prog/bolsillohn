import 'package:get/get.dart';
import 'package:bolsillohn/components/movimientos/models/transaccion_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

// Lista de movimientos con busqueda
class TransaccionesController extends GetxController {
  TransaccionesController({this.cuentaFija});

  final String? cuentaFija;

  final ApiClient _api = ApiClient();

  final RxList<TransaccionModel> items = <TransaccionModel>[].obs;
  final _cargando = false.obs;
  final _cargandoMas = false.obs;
  bool get cargando => _cargando.value;
  bool get cargandoMas => _cargandoMas.value;

  int _page = 1;
  bool _hayMas = true;
  bool get hayMas => _hayMas;

  String? tipo;
  String? categoriaId;
  String? cuentaId;
  String? busqueda;
  DateTime? fechaDesde;
  DateTime? fechaHasta;
  double? montoMin;
  double? montoMax;

  bool get tieneFiltrosActivos =>
      tipo != null ||
      categoriaId != null ||
      (cuentaFija == null && cuentaId != null) ||
      fechaDesde != null ||
      montoMin != null ||
      montoMax != null;

  @override
  void onInit() {
    super.onInit();
    cargarInicial();
  }

  Future<void> cargarInicial() async {
    _page = 1;
    _hayMas = true;
    items.clear();
    _cargando.value = true;
    await _cargarPagina();
    _cargando.value = false;
  }

  Future<void> cargarMas() async {
    if (!_hayMas || _cargandoMas.value || _cargando.value) return;
    _cargandoMas.value = true;
    _page++;
    await _cargarPagina(agregar: true);
    _cargandoMas.value = false;
  }

  void limpiarFiltros() {
    tipo = null;
    categoriaId = null;
    cuentaId = null;
    fechaDesde = null;
    fechaHasta = null;
    montoMin = null;
    montoMax = null;
    cargarInicial();
  }

  Future<void> _cargarPagina({bool agregar = false}) async {
    final query = <String, dynamic>{'page': _page, 'page_size': 20};
    if (busqueda != null && busqueda!.isNotEmpty) query['search'] = busqueda;
    if (tipo != null) query['type'] = tipo;
    if (categoriaId != null) query['category'] = categoriaId;
    final cuenta = cuentaFija ?? cuentaId;
    if (cuenta != null) query['account'] = cuenta;
    if (fechaDesde != null) query['date_from'] = Formatters.apiDate(fechaDesde!);
    if (fechaHasta != null) query['date_to'] = Formatters.apiDate(fechaHasta!);
    if (montoMin != null) query['min_amount'] = montoMin;
    if (montoMax != null) query['max_amount'] = montoMax;
    query['ordering'] = '-date';

    final resultado = await _api.get(endpointTransactions, query: query);
    if (resultado.success && resultado.data is Map<String, dynamic>) {
      final data = resultado.data as Map<String, dynamic>;
      final lista = (data['results'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(TransaccionModel.fromJson)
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

  Future<ApiResult<dynamic>> eliminar(String id) async {
    final resultado = await _api.delete(endpointTransactionDetail(id));
    if (resultado.success) {
      items.removeWhere((t) => t.id == id);
    }
    return resultado;
  }
}
