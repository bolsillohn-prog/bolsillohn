import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/cuentas/models/resumen_cuentas_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

class CuentasController extends GetxController {
  final ApiClient _api = ApiClient();
  final CatalogoController _catalogo = Get.find<CatalogoController>();

  final _cargando = false.obs;
  bool get cargando => _cargando.value;

  final Rxn<ResumenCuentasModel> resumen = Rxn<ResumenCuentasModel>();

  List<CuentaModel> get cuentas => _catalogo.cuentas;

  @override
  void onInit() {
    super.onInit();
    cargar();
  }

  Future<void> cargar() async {
    _cargando.value = true;
    await Future.wait([_catalogo.cargarCuentas(), _cargarResumen()]);
    _cargando.value = false;
  }

  Future<void> _cargarResumen() async {
    final resultado = await _api.get(endpointAccountsSummary);
    if (resultado.success && resultado.data is Map<String, dynamic>) {
      resumen.value = ResumenCuentasModel.fromJson(resultado.data);
    }
  }

  Future<ApiResult<dynamic>> crearCuenta({
    required String name,
    required String type,
    required double initialBalance,
    required bool includeInTotal,
  }) async {
    final resultado = await _api.post(endpointAccounts, body: {
      'name': name,
      'type': type,
      'initial_balance': initialBalance.toStringAsFixed(2),
      'include_in_total': includeInTotal,
      'color': '#334155',
      'icon': CuentaModel.iconoPorTipo(type),
    });
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> archivarCuenta(String id) async {
    final resultado = await _api.post(endpointAccountArchive(id));
    if (resultado.success) await cargar();
    return resultado;
  }

  Future<ApiResult<dynamic>> ajustarSaldoInicial(String id, double nuevoSaldo) async {
    final resultado = await _api.patch(
      endpointAccountDetail(id),
      body: {'initial_balance': nuevoSaldo.toStringAsFixed(2)},
    );
    if (resultado.success) await cargar();
    return resultado;
  }
}
