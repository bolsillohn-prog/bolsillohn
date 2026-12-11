import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/reportes/controllers/reportes_controller.dart';
import 'package:bolsillohn/components/reportes/views/exportar_reporte_sheet.dart';
import 'package:bolsillohn/components/reportes/views/widgets/tab_categorias.dart';
import 'package:bolsillohn/components/reportes/views/widgets/tab_comparar.dart';
import 'package:bolsillohn/components/reportes/views/widgets/tab_tendencia.dart';

class ReportesView extends StatefulWidget {
  const ReportesView({super.key});

  @override
  State<ReportesView> createState() => _ReportesViewState();
}

class _ReportesViewState extends State<ReportesView> {
  int _pestana = 0;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ReportesController>()
        ? Get.find<ReportesController>()
        : Get.put(ReportesController());

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(
              children: [
                Text('Reportes', style: Theme.of(context).appBarTheme.titleTextStyle),
                const Spacer(),
                IconButton(
                  onPressed: () => mostrarExportarReporte(context),
                  icon: const Icon(Icons.ios_share_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Categorías')),
                ButtonSegment(value: 1, label: Text('Tendencia')),
                ButtonSegment(value: 2, label: Text('Comparar')),
              ],
              selected: {_pestana},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _pestana = s.first),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
              children: [
                switch (_pestana) {
                  1 => TabTendencia(controller: controller),
                  2 => TabComparar(controller: controller),
                  _ => TabCategorias(controller: controller),
                },
              ],
            ),
          ),
        ],
      ),
    );
  }
}
