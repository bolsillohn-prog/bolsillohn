import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/recurrentes/controllers/recurrentes_controller.dart';
import 'package:bolsillohn/components/recurrentes/models/pago_recurrente_model.dart';
import 'package:bolsillohn/components/recurrentes/views/nuevo_pago_recurrente_view.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/section_title.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_destacada.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class RecurrentesView extends StatelessWidget {
  const RecurrentesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<RecurrentesController>()
        ? Get.find<RecurrentesController>()
        : Get.put(RecurrentesController());
    final catalogo = Get.find<CatalogoController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pagos recurrentes'),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const NuevoPagoRecurrenteView()),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.cargar,
          child: Obx(() {
            if (controller.cargando && controller.pagos.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              );
            }
            if (controller.pagos.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  EstadoVacio(
                    icono: Icons.repeat_rounded,
                    titulo: 'Sin pagos recurrentes',
                    subtitulo: 'Agrega el alquiler, una suscripción o un servicio para no olvidarlos.',
                  ),
                ],
              );
            }
            final comprometido = controller.comprometidoAlMes;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                TarjetaDestacada(
                  margenSuperior: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Comprometido al mes', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                      const SizedBox(height: 8),
                      Text(
                        Formatters.money(comprometido.abs(), decimals: false),
                        style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SectionTitle(titulo: 'Próximos'),
                TarjetaLista(
                  hijos: controller.pagos.map((p) {
                    final categoria = catalogo.categoriaPorId(p.categoryId);
                    return _filaPago(context, controller, p, categoria?.icon, categoria?.color, categoria?.name);
                  }).toList(),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _filaPago(
    BuildContext context,
    RecurrentesController controller,
    PagoRecurrenteModel pago,
    String? icono,
    String? colorHex,
    String? nombreCategoria,
  ) {
    final subtitulo = [
      pago.frecuenciaEtiqueta,
      if (pago.nextDueDate != null) Formatters.dateShort(pago.nextDueDate!),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CategoryBadge(icono: icono, colorHex: colorHex, nombre: nombreCategoria),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pago.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13), overflow: TextOverflow.ellipsis),
                Text(
                  subtitulo,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: context.surfaceColors.mutedInk),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Formatters.money(pago.amount, decimals: false),
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: pago.type == 'income' ? AppColors.ok : null),
          ),
          SizedBox(
            width: 32,
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.more_vert_rounded, size: 18),
              onSelected: (accion) => _accion(context, controller, pago, accion),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'registrar', child: Text('Registrar ahora')),
                PopupMenuItem(value: 'omitir', child: Text('Omitir próximo')),
                PopupMenuItem(value: 'editar', child: Text('Editar')),
                PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _accion(
    BuildContext context,
    RecurrentesController controller,
    PagoRecurrenteModel pago,
    String accion,
  ) async {
    switch (accion) {
      case 'registrar':
        final resultado = await controller.registrarAhora(pago.id);
        Get.snackbar(
          resultado.success ? 'Listo' : 'No se pudo registrar',
          resultado.success ? 'Se creó el movimiento.' : (resultado.error?.message ?? 'Inténtalo de nuevo.'),
        );
        break;
      case 'omitir':
        final resultado = await controller.omitir(pago.id);
        Get.snackbar(
          resultado.success ? 'Listo' : 'No se pudo omitir',
          resultado.success ? 'Se pasó al siguiente vencimiento.' : (resultado.error?.message ?? 'Inténtalo de nuevo.'),
        );
        break;
      case 'editar':
        Get.to(() => NuevoPagoRecurrenteView(editar: pago));
        break;
      case 'eliminar':
        final confirmar = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('¿Eliminar pago recurrente?'),
            content: Text('Se eliminará "${pago.name}". Esto no borra los movimientos ya registrados.'),
            actions: [
              TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
              TextButton(onPressed: () => Get.back(result: true), child: const Text('Eliminar')),
            ],
          ),
        );
        if (confirmar == true) await controller.eliminar(pago.id);
        break;
    }
  }
}
