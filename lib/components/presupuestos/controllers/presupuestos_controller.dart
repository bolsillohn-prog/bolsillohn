import 'package:get/get.dart';
import 'package:bolsillohn/components/presupuestos/models/presupuesto_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

class PresupuestosController extends GetxController {
  final ApiClient _api = ApiClient();

  final Rx<DateTime> mes = DateTime.now().obs;
  final RxList<PresupuestoModel> presupuestos = <PresupuestoModel>[].obs;
  final _cargando = false.obs;
  bool get cargando => _cargando.value;

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  PresupuestoModel? get total => presupuestos.where((p) => p.esTotal).firstOrNull;
  List<PresupuestoModel> get porCategoria => presupuestos.where((p) => !p.esTotal).toList();

  Future<void> cargar() async {
    _cargando.value = true;
    final resultado = await _api.get(endpointBudgets, query: {'month': Formatters.apiMonth(mes.value)});
    if (resultado.success && resultado.data is List) {
      presupuestos.assignAll(
        (resultado.data as List).whereType<Map<String, dynamic>>().map(PresupuestoModel.fromJson),
      );
    } else {
      presupuestos.clear();
    }
    _cargando.value = false;
  }

  void cambiarMes(int delta) {
    mes.value = DateTime(mes.value.year, mes.value.month + delta, 1);
    cargar();
  }

  Future<ApiResult<dynamic>> crear({String? categoriaId, required double monto}) async {
    final resultado = await _api.post(endpointBudgets, body: {
      if (categoriaId != null) 'category': categoriaId,
      'amount_limit': monto.toStringAsFixed(2),
    });
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> editar(String id, double monto) async {
    final resultado = await _api.patch(endpointBudgetDetail(id), body: {'amount_limit': monto.toStringAsFixed(2)});
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> eliminar(String id) async {
    final resultado = await _api.delete(endpointBudgetDetail(id));
    if (resultado.success) await cargar();
    return resultado;
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
