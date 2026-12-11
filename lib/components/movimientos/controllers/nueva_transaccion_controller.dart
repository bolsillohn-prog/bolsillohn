import 'package:get/get.dart';
import 'package:bolsillohn/components/movimientos/models/transaccion_model.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/shared/models/api_result_model.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

// Formulario para registrar un gasto, un ingreso o una transferencia:
class NuevaTransaccionController extends GetxController {
  final ApiClient _api = ApiClient();

  String? transaccionId;

  final RxInt tipoIndex = 0.obs; // 0 gasto, 1 ingreso, 2 transferencia
  String get tipo => const ['expense', 'income', 'transfer'][tipoIndex.value];

  final RxDouble monto = 0.0.obs;
  final Rxn<String> cuentaId = Rxn<String>();
  final Rxn<String> cuentaDestinoId = Rxn<String>();
  final Rxn<String> categoriaId = Rxn<String>();
  final Rx<DateTime> fecha = DateTime.now().obs;
  final RxString nota = ''.obs;
  final Rxn<String> rutaRecibo = Rxn<String>();

  // Solo aplica en modo edicion: si el movimiento ya tiene una foto de
  // recibo guardada en el servidor (independiente de rutaRecibo, que es
  // para la foto nueva que todavia no se ha subido).
  final RxBool tieneRecibo = false.obs;
  final _subiendoRecibo = false.obs;
  bool get subiendoRecibo => _subiendoRecibo.value;

  final _guardando = false.obs;
  bool get guardando => _guardando.value;

  void cambiarTipo(int index) {
    tipoIndex.value = index;
    categoriaId.value = null;
    cuentaDestinoId.value = null;
  }

  void cargarDesde(TransaccionModel t) {
    transaccionId = t.id;
    _copiarCampos(t);
    fecha.value = t.date;
    tieneRecibo.value = t.hasReceipt;
  }

  // "Duplicar": mismos datos pero como movimiento nuevo (sin transaccionId)
  // y con la fecha de hoy.
  void cargarComoDuplicado(TransaccionModel t) {
    transaccionId = null;
    _copiarCampos(t);
    fecha.value = DateTime.now();
  }

  void _copiarCampos(TransaccionModel t) {
    tipoIndex.value = const ['expense', 'income', 'transfer'].indexOf(t.type);
    monto.value = t.amount;
    cuentaId.value = t.accountId;
    cuentaDestinoId.value = t.toAccountId;
    categoriaId.value = t.categoryId;
    nota.value = t.note ?? '';
  }

  Future<ApiResult<dynamic>> guardar() async {
    _guardando.value = true;

    final campos = <String, String>{
      'type': tipo,
      'amount': monto.value.toStringAsFixed(2),
      'date': Formatters.apiDate(fecha.value),
      'account': cuentaId.value ?? '',
    };
    if (tipo == 'transfer') {
      campos['to_account'] = cuentaDestinoId.value ?? '';
    } else {
      campos['category'] = categoriaId.value ?? '';
    }
    if (nota.value.trim().isNotEmpty) campos['note'] = nota.value.trim();

    final ApiResult<dynamic> resultado;
    if (transaccionId != null) {
      resultado = await _api.patch(
        endpointTransactionDetail(transaccionId!),
        body: campos,
      );
    } else if (rutaRecibo.value != null) {
      resultado = await _api.postMultipart(
        endpointTransactions,
        filePath: rutaRecibo.value!,
        fileField: 'receipt',
        fields: campos,
      );
    } else {
      resultado = await _api.post(endpointTransactions, body: campos);
    }

    _guardando.value = false;
    return resultado;
  }

  // Adjunta o reemplaza la foto de un movimiento que ya existe
  // (POST /transactions/{id}/receipt/, separado de "guardar" porque es un
  // endpoint propio en la API).
  Future<ApiResult<dynamic>> subirRecibo(String rutaArchivo) async {
    if (transaccionId == null) return ApiResult.fail(ApiError.unknown());
    _subiendoRecibo.value = true;
    final resultado = await _api.postMultipart(
      endpointTransactionReceipt(transaccionId!),
      filePath: rutaArchivo,
      fileField: 'receipt',
    );
    if (resultado.success) tieneRecibo.value = true;
    _subiendoRecibo.value = false;
    return resultado;
  }

  Future<ApiResult<dynamic>> quitarRecibo() async {
    if (transaccionId == null) return ApiResult.fail(ApiError.unknown());
    _subiendoRecibo.value = true;
    final resultado = await _api.delete(
      endpointTransactionReceipt(transaccionId!),
    );
    if (resultado.success) tieneRecibo.value = false;
    _subiendoRecibo.value = false;
    return resultado;
  }
}
