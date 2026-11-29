import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/catalogo/models/categoria_model.dart';
import 'package:bolsillohn/components/movimientos/models/transaccion_model.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

// Una fila de movimiento: icono de categoria, titulo, cuenta/fecha y el
// monto con el signo y el color segun el tipo ("txRow" del mockup).
class FilaTransaccion extends StatelessWidget {
  const FilaTransaccion({
    super.key,
    required this.transaccion,
    required this.categoria,
    this.onTap,
  });

  final TransaccionModel transaccion;
  final CategoriaModel? categoria;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cuenta = Get.find<CatalogoController>().cuentaPorId(transaccion.accountId);
    final titulo = transaccion.esTransferencia
        ? 'Transferencia'
        : (categoria?.name ?? 'Sin categoría');
    final subtitulo = '${Formatters.dateShort(transaccion.date)}${cuenta != null ? ' · ${cuenta.name}' : ''}';

    Color? colorMonto;
    String signo;
    if (transaccion.esIngreso) {
      colorMonto = AppColors.ok;
      signo = '+';
    } else if (transaccion.esGasto) {
      colorMonto = null;
      signo = '−';
    } else {
      colorMonto = context.surfaceColors.mutedInk;
      signo = '';
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            transaccion.esTransferencia
                ? CategoryBadge(icono: 'swap', colorHex: '#64748B')
                : CategoryBadge(icono: categoria?.icon, colorHex: categoria?.color, nombre: categoria?.name),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                  Text(subtitulo, style: TextStyle(fontSize: 12, color: context.surfaceColors.mutedInk)),
                ],
              ),
            ),
            Text(
              '$signo${Formatters.money(transaccion.amount)}',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: colorMonto),
            ),
          ],
        ),
      ),
    );
  }
}
