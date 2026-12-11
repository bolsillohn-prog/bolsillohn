import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/movimientos/views/detalle_transaccion_view.dart';
import 'package:bolsillohn/components/movimientos/views/widgets/fila_transaccion.dart';
import 'package:bolsillohn/components/reportes/controllers/reportes_controller.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/section_title.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class TabComparar extends StatefulWidget {
  const TabComparar({super.key, required this.controller});

  final ReportesController controller;

  @override
  State<TabComparar> createState() => _TabCompararState();
}

class _TabCompararState extends State<TabComparar> {
  @override
  void initState() {
    super.initState();
    widget.controller.cargarComparar();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final c = widget.controller;
      if (c.cargandoComparar && c.categoriasAnteriores.isEmpty && c.topGastos.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      final cambios = c.categorias
          .map((item) => (item, c.cambioPorcentual(item.categoryId)))
          .where((par) => par.$2 != null)
          .toList()
        ..sort((a, b) => b.$2!.abs().compareTo(a.$2!.abs()));

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (cambios.isEmpty)
              const EstadoVacio(icono: Icons.compare_arrows_rounded, titulo: 'Sin datos del mes anterior para comparar')
            else
              TarjetaLista(
                hijos: cambios.take(5).map((par) {
                  final (item, cambio) = par;
                  final subio = cambio! > 0;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      children: [
                        Icon(
                          subio ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                          color: subio ? AppColors.danger : AppColors.ok,
                          size: 18,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.categoryName} ${subio ? 'subió' : 'bajó'} ${cambio.abs().round()} %',
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                              Text(
                                'Frente al mes anterior',
                                style: TextStyle(fontSize: 11.5, color: context.surfaceColors.mutedInk),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            const SectionTitle(titulo: 'Gastos más altos'),
            if (c.topGastos.isEmpty)
              const EstadoVacio(icono: Icons.receipt_long_outlined, titulo: 'Sin movimientos este mes')
            else
              TarjetaLista(
                hijos: c.topGastos
                    .map((t) => FilaTransaccion(
                          transaccion: t,
                          onTap: () => Get.to(() => DetalleTransaccionView(transaccion: t)),
                        ))
                    .toList(),
              ),
          ],
        ),
      );
    });
  }
}
