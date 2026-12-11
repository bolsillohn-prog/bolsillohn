import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/cuentas/models/resumen_cuentas_model.dart';
import 'package:bolsillohn/components/presupuestos/models/presupuesto_model.dart';
import 'package:bolsillohn/components/dashboard/models/resumen_reportes_model.dart';
import 'package:bolsillohn/components/movimientos/models/transaccion_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

class DashboardController extends GetxController {
  final ApiClient _api = ApiClient();
  final CatalogoController _catalogo = Get.find<CatalogoController>();

  final _cargando = false.obs;
  bool get cargando => _cargando.value;

  final Rxn<ResumenCuentasModel> resumenCuentas = Rxn<ResumenCuentasModel>();
  final Rxn<ResumenReportesModel> resumenReportes = Rxn<ResumenReportesModel>();
  final Rxn<PresupuestoModel> presupuestoTotal = Rxn<PresupuestoModel>();
  final RxList<TransaccionModel> ultimosMovimientos = <TransaccionModel>[].obs;
  final RxInt notificacionesNoLeidas = 0.obs;

  final Rxn<String> cuentaFiltroId = Rxn<String>();

  List<CuentaModel> get cuentasFiltro => _catalogo.cuentasActivas;

  CuentaModel? get cuentaFiltro => cuentaFiltroId.value == null
      ? null
      : cuentasFiltro.where((c) => c.id == cuentaFiltroId.value).firstOrNull;

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  Future<void> cargar() async {
    _cargando.value = true;
    await Future.wait([
      _cargarResumenCuentas(),
      _cargarResumenReportes(),
      _cargarPresupuesto(),
      _cargarUltimosMovimientos(),
      _cargarNotificaciones(),
    ]);
    _cargando.value = false;
  }

  Future<void> filtrarPorCuenta(String? cuentaId) async {
    cuentaFiltroId.value = cuentaId;
    await _cargarUltimosMovimientos();
  }

  Future<void> _cargarResumenCuentas() async {
    final r = await _api.get(endpointAccountsSummary);
    if (r.success && r.data is Map<String, dynamic>) {
      resumenCuentas.value = ResumenCuentasModel.fromJson(r.data);
    }
  }

  Future<void> _cargarResumenReportes() async {
    final r = await _api.get(endpointReportsSummary);
    if (r.success && r.data is Map<String, dynamic>) {
      resumenReportes.value = ResumenReportesModel.fromJson(r.data);
    }
  }

  Future<void> _cargarPresupuesto() async {
    final r = await _api.get(endpointBudgets);
    if (r.success && r.data is List) {
      final lista = (r.data as List).whereType<Map<String, dynamic>>().map(
        PresupuestoModel.fromJson,
      );
      presupuestoTotal.value = lista.where((p) => p.esTotal).firstOrNull;
    }
  }

  Future<void> _cargarUltimosMovimientos() async {
    final query = {'page_size': 5, 'ordering': '-date'};
    if (cuentaFiltroId.value != null) query['account'] = cuentaFiltroId.value!;
    final r = await _api.get(endpointTransactions, query: query);
    if (r.success && r.data is Map<String, dynamic>) {
      final resultados = (r.data['results'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(TransaccionModel.fromJson)
          .toList();
      ultimosMovimientos.assignAll(resultados);
    }
  }

  Future<void> _cargarNotificaciones() async {
    final r = await _api.get(endpointNotificationsUnreadCount);
    if (r.success && r.data is Map<String, dynamic>) {
      final data = r.data as Map<String, dynamic>;
      notificacionesNoLeidas.value = data['unread'] ?? 0;
    }
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
