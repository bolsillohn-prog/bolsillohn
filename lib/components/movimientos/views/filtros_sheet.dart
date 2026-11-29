import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/movimientos/controllers/transacciones_controller.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';

Future<void> mostrarFiltros(BuildContext context, TransaccionesController controller) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => _FiltrosSheet(controller: controller),
  );
}

class _FiltrosSheet extends StatefulWidget {
  const _FiltrosSheet({required this.controller});

  final TransaccionesController controller;

  @override
  State<_FiltrosSheet> createState() => _FiltrosSheetState();
}

class _FiltrosSheetState extends State<_FiltrosSheet> {
  int _periodo = 0; // 0 este mes, 1 mes pasado, 2 ultimos 3 meses
  String? _categoriaId;
  String? _cuentaId;

  @override
  void initState() {
    super.initState();
    _categoriaId = widget.controller.categoriaId;
    _cuentaId = widget.controller.cuentaId;
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = Get.find<CatalogoController>();
    final categorias = [...catalogo.categoriasGasto, ...catalogo.categoriasIngreso];

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Filtros', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              TextButton(
                onPressed: () {
                  widget.controller.limpiarFiltros();
                  Navigator.pop(context);
                },
                child: const Text('Limpiar'),
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.only(top: 10, bottom: 6), child: Text('Periodo', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
          Wrap(
            spacing: 8,
            children: [
              _chip('Este mes', _periodo == 0, () => setState(() => _periodo = 0)),
              _chip('Mes pasado', _periodo == 1, () => setState(() => _periodo = 1)),
              _chip('3 meses', _periodo == 2, () => setState(() => _periodo = 2)),
            ],
          ),
          const Padding(padding: EdgeInsets.only(top: 14, bottom: 6), child: Text('Categoría', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _chip('Todas', _categoriaId == null, () => setState(() => _categoriaId = null)),
              ...categorias.map((c) => _chip(c.name, _categoriaId == c.id, () => setState(() => _categoriaId = c.id))),
            ],
          ),
          const Padding(padding: EdgeInsets.only(top: 14, bottom: 6), child: Text('Cuenta', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _chip('Todas', _cuentaId == null, () => setState(() => _cuentaId = null)),
              ...catalogo.cuentasActivas.map((c) => _chip(c.name, _cuentaId == c.id, () => setState(() => _cuentaId = c.id))),
            ],
          ),
          const SizedBox(height: 22),
          AppButton(texto: 'Aplicar', onPressed: _aplicar),
        ],
      ),
    );
  }

  Widget _chip(String texto, bool activo, VoidCallback onTap) {
    return ChoiceChip(label: Text(texto), selected: activo, onSelected: (_) => onTap());
  }

  void _aplicar() {
    final ahora = DateTime.now();
    DateTime? desde;
    DateTime? hasta;
    switch (_periodo) {
      case 1:
        final mesPasado = DateTime(ahora.year, ahora.month - 1, 1);
        desde = mesPasado;
        hasta = DateTime(ahora.year, ahora.month, 1).subtract(const Duration(days: 1));
        break;
      case 2:
        desde = DateTime(ahora.year, ahora.month - 2, 1);
        hasta = ahora;
        break;
      default:
        desde = DateTime(ahora.year, ahora.month, 1);
        hasta = ahora;
    }

    widget.controller.fechaDesde = desde;
    widget.controller.fechaHasta = hasta;
    widget.controller.categoriaId = _categoriaId;
    widget.controller.cuentaId = _cuentaId;
    widget.controller.cargarInicial();
    Navigator.pop(context);
  }
}
