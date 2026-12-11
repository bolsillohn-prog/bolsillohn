import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/reportes/controllers/reportes_controller.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class TabTendencia extends StatefulWidget {
  const TabTendencia({super.key, required this.controller});

  final ReportesController controller;

  @override
  State<TabTendencia> createState() => _TabTendenciaState();
}

class _TabTendenciaState extends State<TabTendencia> {
  @override
  void initState() {
    super.initState();
    widget.controller.cargarTendencia();
  }

  static const _meses = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final c = widget.controller;
      if (c.cargandoTendencia && c.tendencia.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (c.tendencia.isEmpty) {
        return const EstadoVacio(icono: Icons.bar_chart_rounded, titulo: 'Sin datos todavía');
      }

      final puntos = c.tendencia;
      final actual = puntos.last;
      final anterior = puntos.length > 1 ? puntos[puntos.length - 2] : null;
      final variacion = (anterior != null && anterior.expense > 0)
          ? ((actual.expense - anterior.expense) / anterior.expense) * 100
          : null;
      final promedio = puntos.fold(0.0, (s, p) => s + p.expense) / puntos.length;
      final maxValor = puntos.fold(0.0, (m, p) => p.expense > m ? p.expense : m);

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gasto de ${Formatters.monthLabel(actual.mes).toLowerCase()}', style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk)),
            const SizedBox(height: 6),
            Text(Formatters.money(actual.expense, decimals: false), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            if (variacion != null) ...[
              const SizedBox(height: 4),
              Text(
                '${variacion >= 0 ? '+' : ''}${variacion.round()} % que el mes anterior',
                style: TextStyle(fontSize: 12.5, color: variacion > 0 ? AppColors.danger : AppColors.ok, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  maxY: maxValor <= 0 ? 100 : maxValor * 1.2,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= puntos.length) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(_meses[puntos[i].mes.month - 1], style: const TextStyle(fontSize: 11)),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(puntos.length, (i) {
                    final esUltimo = i == puntos.length - 1;
                    return BarChartGroupData(x: i, barRods: [
                      BarChartRodData(
                        toY: puntos[i].expense,
                        width: 22,
                        borderRadius: BorderRadius.circular(6),
                        color: esUltimo ? AppColors.primary : context.surfaceColors.border,
                      ),
                    ]);
                  }),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _stat(context, 'Promedio mensual', Formatters.money(promedio, decimals: false))),
                Expanded(
                  child: _stat(
                    context,
                    'Ahorro del mes',
                    Formatters.money(actual.income - actual.expense, decimals: false),
                    color: (actual.income - actual.expense) >= 0 ? AppColors.ok : AppColors.danger,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _stat(BuildContext context, String etiqueta, String valor, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: TextStyle(fontSize: 11.5, color: context.surfaceColors.mutedInk)),
        const SizedBox(height: 4),
        Text(valor, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}
