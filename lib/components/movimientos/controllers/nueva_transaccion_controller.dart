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
  }

  // "Duplicar": mismos datos pero como movimiento nuevo (sin transaccionId)
  // y con la fecha de hoy, como pide el mockup.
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
      resultado = await _api.patch(endpointTransactionDetail(transaccionId!), body: campos);
    } else if (rutaRecibo.value != null) {
      resultado = await _api.postMultipart(
        endpointTransactions,
        filePath: rutaRecibo.value!,
        fileField: 'receipt',
        fields: campos,
      );
    } else {
      resultado = await _api.post(
        endpointTransactions,
        body: campos,
      );
    }

    _guardando.value = false;
    return resultado;
  }
}
