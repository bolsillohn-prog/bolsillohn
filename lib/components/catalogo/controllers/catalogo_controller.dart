import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/models/categoria_model.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

// Cuentas y categorias se usan en casi toda la app 
class CatalogoController extends GetxController {
  final ApiClient _api = ApiClient();

  final RxList<CuentaModel> cuentas = <CuentaModel>[].obs;
  final RxList<CategoriaModel> categoriasGasto = <CategoriaModel>[].obs;
  final RxList<CategoriaModel> categoriasIngreso = <CategoriaModel>[].obs;
  final _cargando = false.obs;
  bool get cargando => _cargando.value;

  Future<void> cargarTodo() async {
    _cargando.value = true;
    await Future.wait([cargarCuentas(), cargarCategorias()]);
    _cargando.value = false;
  }

  Future<void> cargarCuentas() async {
    final resultado = await _api.get(endpointAccounts, query: {'include_archived': 'true'});
    if (resultado.success && resultado.data is List) {
      cuentas.assignAll(
        (resultado.data as List)
            .whereType<Map<String, dynamic>>()
            .map(CuentaModel.fromJson),
      );
    }
  }

  Future<void> cargarCategorias() async {
    final gasto = await _api.get(endpointCategories, query: {'kind': 'expense'});
    if (gasto.success && gasto.data is List) {
      categoriasGasto.assignAll(
        (gasto.data as List).whereType<Map<String, dynamic>>().map(CategoriaModel.fromJson),
      );
    }
    final ingreso = await _api.get(endpointCategories, query: {'kind': 'income'});
    if (ingreso.success && ingreso.data is List) {
      categoriasIngreso.assignAll(
        (ingreso.data as List).whereType<Map<String, dynamic>>().map(CategoriaModel.fromJson),
      );
    }
  }

  CuentaModel? cuentaPorId(String? id) {
    if (id == null) return null;
    for (final c in cuentas) {
      if (c.id == id) return c;
    }
    return null;
  }

  CategoriaModel? categoriaPorId(String? id) {
    if (id == null) return null;
    for (final c in [...categoriasGasto, ...categoriasIngreso]) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<CuentaModel> get cuentasActivas =>
      cuentas.where((c) => !c.isArchived).toList();

  Future<ApiResult<dynamic>> crearCategoria({
    required String name,
    required String kind,
    required String icon,
    required String color,
  }) async {
    final resultado = await _api.post(endpointCategories, body: {
      'name': name,
      'kind': kind,
      'icon': icon,
      'color': color,
    });
    if (resultado.success) await cargarCategorias();
    return resultado;
  }

  Future<ApiResult<dynamic>> editarCategoria(
    String id, {
    required String name,
    required String icon,
    required String color,
  }) async {
    final resultado = await _api.patch(endpointCategoryDetail(id), body: {
      'name': name,
      'icon': icon,
      'color': color,
    });
    if (resultado.success) await cargarCategorias();
    return resultado;
  }

  // Si la categoria ya tiene movimientos, el backend la archiva en vez de
  // borrarla (para conservar el historial); en ambos casos deja de
  // aparecer en la lista.
  Future<ApiResult<dynamic>> eliminarCategoria(String id) async {
    final resultado = await _api.delete(endpointCategoryDetail(id));
    if (resultado.success) await cargarCategorias();
    return resultado;
  }
}
