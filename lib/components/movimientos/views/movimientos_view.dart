import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/movimientos/controllers/transacciones_controller.dart';
import 'package:bolsillohn/components/movimientos/models/transaccion_model.dart';
import 'package:bolsillohn/components/movimientos/views/filtros_sheet.dart';
import 'package:bolsillohn/components/movimientos/views/widgets/fila_transaccion.dart';
import 'package:bolsillohn/components/movimientos/views/detalle_transaccion_view.dart';
import 'package:bolsillohn/components/shared/widgets/estado_vacio.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class MovimientosView extends StatefulWidget {
  const MovimientosView({super.key});

  @override
  State<MovimientosView> createState() => _MovimientosViewState();
}

class _MovimientosViewState extends State<MovimientosView> {
  late final TransaccionesController _controller;
  final ScrollController _scroll = ScrollController();
  final TextEditingController _busqueda = TextEditingController();
  int _filtroTipo = 0; // 0 todos, 1 gastos, 2 ingresos

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<TransaccionesController>()
        ? Get.find<TransaccionesController>()
        : Get.put(TransaccionesController());
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 200) {
        _controller.cargarMas();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _busqueda.dispose();
    super.dispose();
  }

  void _elegirTipo(int indice) {
    setState(() => _filtroTipo = indice);
    _controller.tipo = switch (indice) { 1 => 'expense', 2 => 'income', _ => null };
    _controller.cargarInicial();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(
              children: [
                Text('Movimientos', style: Theme.of(context).appBarTheme.titleTextStyle),
                const Spacer(),
                IconButton(
                  onPressed: () async {
                    await mostrarFiltros(context, _controller);
                    setState(() {});
                  },
                  icon: Badge(
                    isLabelVisible: _controller.tieneFiltrosActivos,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
            child: TextField(
              controller: _busqueda,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, size: 20),
                hintText: 'Buscar',
              ),
              onSubmitted: (v) {
                _controller.busqueda = v;
                _controller.cargarInicial();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _chip('Todos', 0),
                const SizedBox(width: 8),
                _chip('Gastos', 1),
                const SizedBox(width: 8),
                _chip('Ingresos', 2),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (_controller.cargando) {
                return const Center(child: CircularProgressIndicator());
              }
              if (_controller.items.isEmpty) {
                return const EstadoVacio(
                  icono: Icons.receipt_long_outlined,
                  titulo: 'No hay movimientos',
                  subtitulo: 'Prueba con otra búsqueda o quita los filtros.',
                );
              }
              final grupos = _agruparPorDia(_controller.items);
              return ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                itemCount: grupos.length + (_controller.cargandoMas ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= grupos.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final grupo = grupos[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              grupo.etiqueta,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: context.surfaceColors.mutedInk,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              Formatters.money(grupo.total, decimals: false),
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.surfaceColors.mutedInk),
                            ),
                          ],
                        ),
                      ),
                      ...grupo.items.map(
                        (t) => FilaTransaccion(
                          transaccion: t,
                          categoria: Get.find<CatalogoController>().categoriaPorId(t.categoryId),
                          onTap: () => Get.to(() => DetalleTransaccionView(transaccion: t)),
                        ),
                      ),
                    ],
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _chip(String texto, int indice) {
    final activo = _filtroTipo == indice;
    return ChoiceChip(
      label: Text(texto),
      selected: activo,
      onSelected: (_) => _elegirTipo(indice),
    );
  }

  List<_GrupoDia> _agruparPorDia(List<TransaccionModel> items) {
    final grupos = <_GrupoDia>[];
    for (final t in items) {
      if (grupos.isNotEmpty && _mismoDia(grupos.last.items.first.date, t.date)) {
        grupos.last.items.add(t);
      } else {
        grupos.add(_GrupoDia(items: [t]));
      }
    }
    return grupos;
  }

  bool _mismoDia(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}

class _GrupoDia {
  _GrupoDia({required this.items});
  final List<TransaccionModel> items;

  String get etiqueta {
    final fecha = items.first.date;
    final hoy = DateTime.now();
    final ayer = hoy.subtract(const Duration(days: 1));
    if (_mismoDia(fecha, hoy)) return 'HOY';
    if (_mismoDia(fecha, ayer)) return 'AYER';
    return Formatters.dateShort(fecha).toUpperCase();
  }

  double get total {
    var suma = 0.0;
    for (final t in items) {
      if (t.esIngreso) {
        suma += t.amount;
      } else if (t.esGasto) {
        suma -= t.amount;
      }
    }
    return suma;
  }

  bool _mismoDia(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}
