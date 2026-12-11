import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/presupuestos/models/presupuesto_model.dart';
import 'package:bolsillohn/components/shared/widgets/barra_progreso.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

// Una fila de presupuesto por categoria, con su barra de avance.
class FilaPresupuesto extends StatelessWidget {
  const FilaPresupuesto({super.key, required this.presupuesto, this.onTap});

  final PresupuestoModel presupuesto;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final categoria = Get.find<CatalogoController>().categoriaPorId(
      presupuesto.categoryId,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CategoryBadge(
              icono: categoria?.icon,
              colorHex: categoria?.color,
              nombre: presupuesto.categoryName,
              tamano: 34,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        presupuesto.categoryName ?? 'Sin categoría',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(fontSize: 12.5),
                          children: [
                            TextSpan(
                              text: Formatters.money(
                                presupuesto.spent,
                                decimals: false,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' / ${Formatters.money(presupuesto.amountLimit, decimals: false)}',
                              style: TextStyle(
                                color: context.surfaceColors.mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BarraProgreso(
                    porcentaje: presupuesto.percent,
                    estado: presupuesto.status,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
