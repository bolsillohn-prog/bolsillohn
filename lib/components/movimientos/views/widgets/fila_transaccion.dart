import 'package:flutter/material.dart';
import 'package:bolsillohn/components/movimientos/models/transaccion_model.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

// Una fila de movimiento: icono de categoria, titulo, cuenta/fecha y el
// monto con el signo y el color segun el tipo.
//
// El propio movimiento ya trae el nombre/color/icono de su categoria y el
// nombre de su cuenta, asi que esta fila no depende de que esa categoria o
// cuenta sigan activas en el catalogo local.
class FilaTransaccion extends StatelessWidget {
  const FilaTransaccion({super.key, required this.transaccion, this.onTap});

  final TransaccionModel transaccion;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final titulo = transaccion.esTransferencia
        ? 'Transferencia'
        : (transaccion.categoryName ?? 'Sin categoría');
    final subtitulo = transaccion.esTransferencia
        ? '${Formatters.dateShort(transaccion.date)}${transaccion.toAccountName != null ? ' · a ${transaccion.toAccountName}' : ''}'
        : '${Formatters.dateShort(transaccion.date)}${transaccion.accountName != null ? ' · ${transaccion.accountName}' : ''}';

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
                ? const CategoryBadge(icono: 'swap', colorHex: '#64748B')
                : CategoryBadge(
                    icono: transaccion.categoryIcon,
                    colorHex: transaccion.categoryColor,
                    nombre: transaccion.categoryName,
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitulo,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.surfaceColors.mutedInk,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              '$signo${Formatters.money(transaccion.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: colorMonto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
