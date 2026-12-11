import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/reportes/controllers/reportes_controller.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/iconos_categoria.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class TabCategorias extends StatelessWidget {
  const TabCategorias({super.key, required this.controller});

  final ReportesController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.cargandoCategorias && controller.categorias.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: () => controller.cambiarMes(-1), icon: const Icon(Icons.chevron_left_rounded)),
                Text(Formatters.monthLabel(controller.mes.value), style: const TextStyle(fontWeight: FontWeight.w700)),
                IconButton(onPressed: () => controller.cambiarMes(1), icon: const Icon(Icons.chevron_right_rounded)),
              ],
            ),
          ),
          if (controller.categorias.isEmpty)
            const EstadoVacio(
              icono: Icons.pie_chart_outline_rounded,
              titulo: 'Sin gastos este mes',
            )
          else ...[
            SizedBox(
              height: 190,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 58,
                      sections: List.generate(controller.categorias.length, (i) {
                        final item = controller.categorias[i];
                        final color = item.categoryColor != null
                            ? IconosCategoria.color(item.categoryColor)
                            : AppColors.categoryColors[i % AppColors.categoryColors.length];
                        return PieChartSectionData(
                          value: item.amount <= 0 ? 0.001 : item.amount,
                          color: color,
                          radius: 26,
                          showTitle: false,
                        );
                      }),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Total', style: TextStyle(fontSize: 11.5, color: context.surfaceColors.mutedInk)),
                      Text(
                        Formatters.money(controller.totalGastoMes, decimals: false),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(controller.categorias.length, (i) {
              final item = controller.categorias[i];
              final color = item.categoryColor != null
                  ? IconosCategoria.color(item.categoryColor)
                  : AppColors.categoryColors[i % AppColors.categoryColors.length];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 10),
                    Expanded(child: Text(item.categoryName, style: const TextStyle(fontSize: 13))),
                    Text('${item.percent.round()} %', style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk)),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 78,
                      child: Text(
                        Formatters.money(item.amount, decimals: false),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      );
    });
  }
}
