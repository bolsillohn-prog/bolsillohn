import 'package:get/get.dart';
import 'package:bolsillohn/components/recurrentes/models/pago_recurrente_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

class RecurrentesController extends GetxController {
  final ApiClient _api = ApiClient();

  final RxList<PagoRecurrenteModel> pagos = <PagoRecurrenteModel>[].obs;
  final _cargando = false.obs;
  bool get cargando => _cargando.value;

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  // Lo que se gasta/recibe al mes, calculado en la app (el backend no lo
  // trae listo): normaliza cada frecuencia a un equivalente mensual.
  double get comprometidoAlMes {
    var total = 0.0;
    for (final p in pagos) {
      final signo = p.type == 'income' ? 1 : -1;
      switch (p.frequency) {
        case 'weekly':
          total += signo * p.amount * 4.33;
          break;
        case 'biweekly':
          total += signo * p.amount * 2.17;
          break;
        case 'quarterly':
          total += signo * p.amount / 3;
          break;
        case 'yearly':
          total += signo * p.amount / 12;
          break;
        default:
          total += signo * p.amount;
      }
    }
    return total;
  }

  Future<void> cargar() async {
    _cargando.value = true;
    final resultado = await _api.get(endpointRecurringPayments);
    if (resultado.success && resultado.data is List) {
      final lista = (resultado.data as List)
          .whereType<Map<String, dynamic>>()
          .map(PagoRecurrenteModel.fromJson)
          .toList()
        ..sort((a, b) => (a.nextDueDate ?? DateTime(2100)).compareTo(b.nextDueDate ?? DateTime(2100)));
      pagos.assignAll(lista);
    }
    _cargando.value = false;
  }

  Future<ApiResult<dynamic>> crear({
    required String nombre,
    required String tipo,
    required double monto,
    required String cuentaId,
    required String categoriaId,
    required String frecuencia,
    required DateTime fechaInicio,
    required int diasAntes,
    required bool autoRegistrar,
  }) async {
    final resultado = await _api.post(endpointRecurringPayments, body: {
      'name': nombre,
      'type': tipo,
      'amount': monto.toStringAsFixed(2),
      'account': cuentaId,
      'category': categoriaId,
      'frequency': frecuencia,
      'start_date': Formatters.apiDate(fechaInicio),
      'remind_days_before': diasAntes,
      'auto_register': autoRegistrar,
    });
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> editar(
    String id, {
    required String nombre,
    required double monto,
    required String cuentaId,
    required String categoriaId,
    required String frecuencia,
    required DateTime fechaInicio,
    required int diasAntes,
    required bool autoRegistrar,
  }) async {
    final resultado = await _api.patch(endpointRecurringPaymentDetail(id), body: {
      'name': nombre,
      'amount': monto.toStringAsFixed(2),
      'account': cuentaId,
      'category': categoriaId,
      'frequency': frecuencia,
      'start_date': Formatters.apiDate(fechaInicio),
      'remind_days_before': diasAntes,
      'auto_register': autoRegistrar,
    });
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> eliminar(String id) async {
    final resultado = await _api.delete(endpointRecurringPaymentDetail(id));
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> registrarAhora(String id) async {
    final resultado = await _api.post(endpointRecurringPaymentRegister(id));
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> omitir(String id) async {
    final resultado = await _api.post(endpointRecurringPaymentSkip(id));
    if (resultado.success) await cargar();
    return resultado;
  }
}
