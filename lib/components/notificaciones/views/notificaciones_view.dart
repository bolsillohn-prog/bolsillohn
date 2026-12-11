import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/notificaciones/controllers/notificaciones_controller.dart';
import 'package:bolsillohn/components/notificaciones/models/notificacion_model.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class NotificacionesView extends StatefulWidget {
  const NotificacionesView({super.key});

  @override
  State<NotificacionesView> createState() => _NotificacionesViewState();
}

class _NotificacionesViewState extends State<NotificacionesView> {
  final NotificacionesController _controller = Get.isRegistered<NotificacionesController>()
      ? Get.find<NotificacionesController>()
      : Get.put(NotificacionesController());
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 200) {
        _controller.cargarMas();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          Obx(() => _controller.noLeidas.value > 0
              ? TextButton(
                  onPressed: _controller.marcarTodasLeidas,
                  child: const Text('Marcar todas'),
                )
              : const SizedBox.shrink()),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _controller.cargarInicial,
          child: Obx(() {
            if (_controller.cargando && _controller.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_controller.items.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  EstadoVacio(
                    icono: Icons.notifications_none_rounded,
                    titulo: 'Sin notificaciones',
                    subtitulo: 'Aquí verás los avisos de presupuestos, recurrentes y metas.',
                  ),
                ],
              );
            }
            return ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                TarjetaLista(hijos: _controller.items.map(_fila).toList()),
                if (_controller.cargandoMas)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _fila(NotificacionModel n) {
    return InkWell(
      onTap: () => _controller.marcarLeida(n.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Icon(_iconoPorTipo(n.kind), size: 20, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.title,
                    style: TextStyle(fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(n.body, style: TextStyle(fontSize: 12.5, color: context.surfaceColors.mutedInk)),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.tiempoRelativo(n.createdAt),
                    style: TextStyle(fontSize: 11, color: context.surfaceColors.mutedInk),
                  ),
                ],
              ),
            ),
            if (!n.isRead)
              Container(
                margin: const EdgeInsets.only(top: 5, right: 4),
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
              ),
            IconButton(
              onPressed: () => _controller.eliminar(n.id),
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconoPorTipo(String kind) {
    switch (kind) {
      case 'budget_80':
        return Icons.warning_amber_rounded;
      case 'budget_100':
        return Icons.error_outline_rounded;
      case 'recurring_reminder':
        return Icons.alarm_rounded;
      case 'recurring_registered':
        return Icons.check_circle_outline_rounded;
      case 'goal_reached':
        return Icons.flag_rounded;
      case 'weekly_summary':
      case 'monthly_summary':
        return Icons.bar_chart_rounded;
      default:
        return Icons.campaign_outlined;
    }
  }
}
