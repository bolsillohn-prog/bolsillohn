import 'package:get/get.dart';
import 'package:bolsillohn/components/metas/models/aporte_model.dart';
import 'package:bolsillohn/components/metas/models/meta_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

class MetasController extends GetxController {
  final ApiClient _api = ApiClient();

  final RxList<MetaModel> metas = <MetaModel>[].obs;
  final _cargando = false.obs;
  bool get cargando => _cargando.value;

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  List<MetaModel> get enCurso => metas.where((m) => !m.isCompleted).toList();
  List<MetaModel> get completadas => metas.where((m) => m.isCompleted).toList();

  Future<void> cargar() async {
    _cargando.value = true;
    final resultado = await _api.get(endpointGoals);
    if (resultado.success && resultado.data is List) {
      metas.assignAll(
        (resultado.data as List).whereType<Map<String, dynamic>>().map(MetaModel.fromJson),
      );
    }
    _cargando.value = false;
  }

  Future<ApiResult<dynamic>> crear({
    required String nombre,
    required double montoObjetivo,
    required DateTime fechaObjetivo,
  }) async {
    final resultado = await _api.post(endpointGoals, body: {
      'name': nombre,
      'target_amount': montoObjetivo.toStringAsFixed(2),
      'target_date': Formatters.apiDate(fechaObjetivo),
    });
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> obtenerDetalle(String id) => _api.get(endpointGoalDetail(id));

  Future<ApiResult<dynamic>> editar(
    String id, {
    required String nombre,
    required double montoObjetivo,
    DateTime? fechaObjetivo,
  }) async {
    final resultado = await _api.patch(endpointGoalDetail(id), body: {
      'name': nombre,
      'target_amount': montoObjetivo.toStringAsFixed(2),
      'target_date': fechaObjetivo != null ? Formatters.apiDate(fechaObjetivo) : null,
    });
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> listarAportes(String id) => _api.get(endpointGoalContributions(id));

  Future<ApiResult<dynamic>> aportar(String id, {required double monto, String? nota}) async {
    final resultado = await _api.post(endpointGoalContributions(id), body: {
      'amount': monto.toStringAsFixed(2),
      'date': Formatters.apiDate(DateTime.now()),
      if (nota != null && nota.trim().isNotEmpty) 'note': nota.trim(),
    });
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> eliminarAporte(String id, String aporteId) async {
    final resultado = await _api.delete(endpointGoalContributionDetail(id, aporteId));
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> eliminarMeta(String id) async {
    final resultado = await _api.delete(endpointGoalDetail(id));
    if (resultado.success) await cargar();
    return resultado;
  }
}

List<AporteModel> aportesDesde(dynamic data) {
  if (data is! List) return [];
  return data.whereType<Map<String, dynamic>>().map(AporteModel.fromJson).toList();
}
