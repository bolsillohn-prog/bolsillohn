import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/metas/controllers/metas_controller.dart';
import 'package:bolsillohn/components/metas/models/aporte_model.dart';
import 'package:bolsillohn/components/metas/models/meta_model.dart';
import 'package:bolsillohn/components/metas/views/aportar_meta_sheet.dart';
import 'package:bolsillohn/components/metas/views/nueva_meta_view.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/barra_progreso.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/shared/widgets/section_title.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_destacada.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class DetalleMetaView extends StatefulWidget {
  const DetalleMetaView({super.key, required this.metaId});

  final String metaId;

  @override
  State<DetalleMetaView> createState() => _DetalleMetaViewState();
}

class _DetalleMetaViewState extends State<DetalleMetaView> {
  final MetasController _controller = Get.find<MetasController>();
  MetaModel? _meta;
  List<AporteModel> _aportes = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    final resultados = await Future.wait([
      _controller.obtenerDetalle(widget.metaId),
      _controller.listarAportes(widget.metaId),
    ]);
    if (!mounted) return;
    final detalle = resultados[0];
    final aportes = resultados[1];
    setState(() {
      if (detalle.success && detalle.data is Map<String, dynamic>) {
        _meta = MetaModel.fromJson(detalle.data);
      }
      if (aportes.success) _aportes = aportesDesde(aportes.data);
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final meta = _meta;

    return Scaffold(
      appBar: AppBar(
        title: Text(meta?.name ?? 'Meta'),
        actions: [
          if (meta != null)
            IconButton(
              onPressed: () async {
                await Get.to(() => NuevaMetaView(editar: meta));
                _cargar();
              },
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(onPressed: _confirmarEliminar, icon: const Icon(Icons.delete_outline_rounded)),
        ],
      ),
      body: SafeArea(
        child: _cargando
            ? const Center(child: CircularProgressIndicator())
            : meta == null
                ? const Center(child: Text('No se pudo cargar la meta.'))
                : RefreshIndicator(
                    onRefresh: _cargar,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                      children: [
                        TarjetaDestacada(
                          margenSuperior: 0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${meta.percent.round()} %',
                                style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${Formatters.money(meta.savedAmount, decimals: false)} de ${Formatters.money(meta.targetAmount, decimals: false)}',
                                style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                              ),
                              const SizedBox(height: 12),
                              BarraProgreso(porcentaje: meta.percent, sobreOscuro: true),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: _stat(context, 'Ahorrado', Formatters.money(meta.savedAmount, decimals: false)),
                            ),
                            Expanded(
                              child: _stat(context, 'Falta', Formatters.money(meta.remaining, decimals: false)),
                            ),
                          ],
                        ),
                        const SectionTitle(titulo: 'Aportes'),
                        if (_aportes.isEmpty)
                          const EstadoVacio(icono: Icons.savings_outlined, titulo: 'Sin aportes todavía')
                        else
                          TarjetaLista(
                            hijos: _aportes.map((a) => _filaAporte(a)).toList(),
                          ),
                        const SizedBox(height: 20),
                        if (!meta.isCompleted)
                          AppButton(
                            texto: 'Aportar',
                            onPressed: () async {
                              final guardado = await mostrarAportarMeta(context, metaId: meta.id, nombreMeta: meta.name);
                              if (guardado == true) _cargar();
                            },
                          ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _stat(BuildContext context, String etiqueta, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: TextStyle(fontSize: 11.5, color: context.surfaceColors.mutedInk)),
        const SizedBox(height: 4),
        Text(valor, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _filaAporte(AporteModel aporte) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Aporte', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(Formatters.dateMedium(aporte.date), style: const TextStyle(fontSize: 11.5)),
              ],
            ),
          ),
          Text(
            '+${Formatters.money(aporte.amount, decimals: false)}',
            style: const TextStyle(color: AppColors.ok, fontWeight: FontWeight.w700),
          ),
          IconButton(
            onPressed: () => _confirmarEliminarAporte(aporte),
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminarAporte(AporteModel aporte) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar aporte?'),
        content: const Text('El progreso de la meta se revertirá.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmar != true) return;

    final resultado = await _controller.eliminarAporte(widget.metaId, aporte.id);
    if (resultado.success) {
      _cargar();
    } else {
      Get.snackbar('No se pudo eliminar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }

  Future<void> _confirmarEliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar meta?'),
        content: const Text('Se eliminará la meta y todos sus aportes.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmar != true) return;

    final resultado = await _controller.eliminarMeta(widget.metaId);
    if (resultado.success) {
      Get.back();
      Get.snackbar('Listo', 'Meta eliminada.');
    } else {
      Get.snackbar('No se pudo eliminar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
