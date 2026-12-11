import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:bolsillohn/components/dashboard/models/resumen_reportes_model.dart';
import 'package:bolsillohn/components/movimientos/models/transaccion_model.dart';
import 'package:bolsillohn/components/reportes/models/reporte_categoria_item.dart';
import 'package:bolsillohn/components/reportes/models/reporte_tendencia_punto.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

class ReportesController extends GetxController {
  final ApiClient _api = ApiClient();

  final Rx<DateTime> mes = DateTime.now().obs;

  final RxList<ReporteCategoriaItem> categorias = <ReporteCategoriaItem>[].obs;
  final _totalCategorias = 0.0.obs;
  final Rxn<ResumenReportesModel> resumenMes = Rxn<ResumenReportesModel>();
  final _cargandoCategorias = false.obs;
  bool get cargandoCategorias => _cargandoCategorias.value;

  final RxList<ReporteTendenciaPunto> tendencia = <ReporteTendenciaPunto>[].obs;
  final _cargandoTendencia = false.obs;
  bool get cargandoTendencia => _cargandoTendencia.value;

  final RxList<ReporteCategoriaItem> categoriasAnteriores = <ReporteCategoriaItem>[].obs;
  final RxList<TransaccionModel> topGastos = <TransaccionModel>[].obs;
  final _cargandoComparar = false.obs;
  bool get cargandoComparar => _cargandoComparar.value;

  @override
  void onInit() {
    super.onInit();
    cargarCategorias();
  }

  // El total del periodo lo da el propio servidor (gastos que no caen en
  // ninguna categoria tambien cuentan ahi, por eso no se suma a mano).
  double get totalGastoMes => _totalCategorias.value;

  void cambiarMes(int delta) {
    mes.value = DateTime(mes.value.year, mes.value.month + delta, 1);
    cargarCategorias();
  }

  Future<void> cargarCategorias() async {
    _cargandoCategorias.value = true;
    final mesTexto = Formatters.apiMonth(mes.value);
    final resultados = await Future.wait([
      _api.get(endpointReportsByCategory, query: {'month': mesTexto, 'type': 'expense'}),
      _api.get(endpointReportsSummary, query: {'month': mesTexto}),
    ]);
    final porCategoria = resultados[0];
    final resumen = resultados[1];
    if (porCategoria.success && porCategoria.data is Map<String, dynamic>) {
      final reporte = ReporteCategorias.fromJson(porCategoria.data);
      categorias.assignAll(reporte.items);
      _totalCategorias.value = reporte.total;
    }
    if (resumen.success && resumen.data is Map<String, dynamic>) {
      resumenMes.value = ResumenReportesModel.fromJson(resumen.data);
    }
    _cargandoCategorias.value = false;
  }

  Future<void> cargarTendencia() async {
    if (tendencia.isNotEmpty) return;
    _cargandoTendencia.value = true;
    final resultado = await _api.get(endpointReportsTrend, query: {'months': 6});
    if (resultado.success) tendencia.assignAll(listaTendenciaDesde(resultado.data));
    _cargandoTendencia.value = false;
  }

  Future<void> cargarComparar() async {
    _cargandoComparar.value = true;
    final mesAnterior = DateTime(mes.value.year, mes.value.month - 1, 1);
    final resultados = await Future.wait([
      _api.get(endpointReportsByCategory, query: {'month': Formatters.apiMonth(mesAnterior), 'type': 'expense'}),
      _api.get(endpointTransactions, query: {
        'month': Formatters.apiMonth(mes.value),
        'type': 'expense',
        'ordering': '-amount',
        'page_size': 3,
      }),
    ]);
    final anteriores = resultados[0];
    final topGastosResultado = resultados[1];
    if (anteriores.success && anteriores.data is Map<String, dynamic>) {
      categoriasAnteriores.assignAll(ReporteCategorias.fromJson(anteriores.data).items);
    }
    if (topGastosResultado.success && topGastosResultado.data is Map<String, dynamic>) {
      final lista = (topGastosResultado.data['results'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(TransaccionModel.fromJson)
          .toList();
      topGastos.assignAll(lista);
    }
    _cargandoComparar.value = false;
  }

  // El cambio porcentual de una categoria frente al mes anterior; null si no
  // habia gasto en el mes anterior para compararlo.
  double? cambioPorcentual(String? categoriaId) {
    final actual = categorias.where((c) => c.categoryId == categoriaId).fold(0.0, (s, c) => s + c.amount);
    final anterior = categoriasAnteriores.where((c) => c.categoryId == categoriaId).fold(0.0, (s, c) => s + c.amount);
    if (anterior == 0) return null;
    return ((actual - anterior) / anterior) * 100;
  }

  // Descarga el reporte con la sesion y lo guarda en un archivo temporal;
  // quien llama decide si lo comparte.
  Future<ApiResult<String>> exportar({
    required String formato,
    required DateTime desde,
    required DateTime hasta,
  }) async {
    final token = Get.find<SessionController>().accessToken.value;
    try {
      final uri = Uri.https(hostApi, endpointReportsExport, {
        'export_format': formato,
        'date_from': Formatters.apiDate(desde),
        'date_to': Formatters.apiDate(hasta),
      });
      final respuesta = await http.get(
        uri,
        headers: {if (token != null) 'Authorization': 'Bearer $token'},
      );

      if (respuesta.statusCode == 200) {
        final carpeta = await getTemporaryDirectory();
        final extension = formato == 'pdf' ? 'pdf' : 'csv';
        final archivo = File('${carpeta.path}/reporte_bolsillohn.$extension');
        await archivo.writeAsBytes(respuesta.bodyBytes);
        return ApiResult.ok(archivo.path, statusCode: 200);
      }

      try {
        final cuerpo = json.decode(utf8.decode(respuesta.bodyBytes));
        if (cuerpo is Map<String, dynamic> && cuerpo['error'] is Map) {
          return ApiResult.fail(
            ApiError.fromJson(Map<String, dynamic>.from(cuerpo['error'])),
            statusCode: respuesta.statusCode,
          );
        }
      } catch (_) {}
      return ApiResult.fail(ApiError.unknown(), statusCode: respuesta.statusCode);
    } catch (_) {
      return ApiResult.fail(ApiError.connection());
    }
  }
}
