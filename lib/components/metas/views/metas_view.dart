import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/metas/controllers/metas_controller.dart';
import 'package:bolsillohn/components/metas/models/meta_model.dart';
import 'package:bolsillohn/components/metas/views/detalle_meta_view.dart';
import 'package:bolsillohn/components/metas/views/nueva_meta_view.dart';
import 'package:bolsillohn/components/shared/widgets/barra_progreso.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class MetasView extends StatefulWidget {
  const MetasView({super.key});

  @override
  State<MetasView> createState() => _MetasViewState();
}

class _MetasViewState extends State<MetasView> {
  int _pestana = 0;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<MetasController>()
        ? Get.find<MetasController>()
        : Get.put(MetasController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Metas de ahorro'),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const NuevaMetaView()),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.cargar,
          child: Obx(() {
            if (controller.cargando && controller.metas.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            final lista = _pestana == 0 ? controller.enCurso : controller.completadas;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('En curso')),
                    ButtonSegment(value: 1, label: Text('Completadas')),
                  ],
                  selected: {_pestana},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _pestana = s.first),
                ),
                const SizedBox(height: 16),
                if (lista.isEmpty)
                  EstadoVacio(
                    icono: Icons.savings_outlined,
                    titulo: _pestana == 0 ? 'Sin metas en curso' : 'Aún no completas ninguna meta',
                    subtitulo: _pestana == 0 ? 'Crea una meta para empezar a ahorrar.' : null,
                  )
                else
                  TarjetaLista(
                    hijos: lista.map((m) => _filaMeta(context, m)).toList(),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _filaMeta(BuildContext context, MetaModel meta) {
    return InkWell(
      onTap: () => Get.to(() => DetalleMetaView(metaId: meta.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(meta.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('${meta.percent.round()} %', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${Formatters.money(meta.savedAmount, decimals: false)} de ${Formatters.money(meta.targetAmount, decimals: false)}',
              style: TextStyle(fontSize: 12, color: context.surfaceColors.mutedInk),
            ),
            const SizedBox(height: 8),
            BarraProgreso(porcentaje: meta.percent),
          ],
        ),
      ),
    );
  }
}
