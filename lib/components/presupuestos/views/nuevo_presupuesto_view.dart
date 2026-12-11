import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/catalogo/models/categoria_model.dart';
import 'package:bolsillohn/components/presupuestos/controllers/presupuestos_controller.dart';
import 'package:bolsillohn/components/presupuestos/models/presupuesto_model.dart';
import 'package:bolsillohn/components/presupuestos/views/detalle_presupuesto_view.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/utils/miles_input_formatter.dart';

class NuevoPresupuestoView extends StatefulWidget {
  const NuevoPresupuestoView({super.key});

  @override
  State<NuevoPresupuestoView> createState() => _NuevoPresupuestoViewState();
}

class _NuevoPresupuestoViewState extends State<NuevoPresupuestoView> {
  CategoriaModel? _categoria;
  bool _esTotal = false;
  bool _guardando = false;
  final _montoController = TextEditingController();

  @override
  void dispose() {
    _montoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo presupuesto')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            const Text('Categoría', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _elegirCategoria,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor, width: 1.4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    if (!_esTotal && _categoria != null) ...[
                      CategoryBadge(icono: _categoria!.icon, colorHex: _categoria!.color, nombre: _categoria!.name, tamano: 28),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        _esTotal ? 'Presupuesto total (todas las categorías)' : (_categoria?.name ?? 'Elegir categoría'),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _montoController,
              label: 'Monto mensual',
              hint: 'L 0.00',
              teclado: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [MilesInputFormatter()],
            ),
            const SizedBox(height: 24),
            AppButton(texto: 'Guardar presupuesto', cargando: _guardando, onPressed: _guardar),
          ],
        ),
      ),
    );
  }

  // El API solo permite un presupuesto total y uno por categoría (no son
  // por mes: el mismo límite aplica siempre, "month" solo sirve para ver el
  // avance de ese mes). Por eso aquí no se deja elegir algo que ya tiene
  // presupuesto; se manda a editar el que ya existe.
  Future<void> _elegirCategoria() async {
    final presupuestos = Get.find<PresupuestosController>();
    final yaTieneTotal = presupuestos.total;
    final categoriasConPresupuesto = presupuestos.porCategoria.map((p) => p.categoryId).toSet();
    final categorias = Get.find<CatalogoController>().categoriasGasto;

    final seleccion = await showModalBottomSheet<Object>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.apps_rounded),
              title: const Text('Presupuesto total (todas las categorías)'),
              subtitle: yaTieneTotal != null ? const Text('Ya existe · toca para editarlo') : null,
              trailing: yaTieneTotal != null ? const Icon(Icons.chevron_right_rounded) : null,
              onTap: () => Navigator.pop(context, yaTieneTotal ?? 'total'),
            ),
            const Divider(height: 1),
            ...categorias.map((c) {
              final existente = categoriasConPresupuesto.contains(c.id);
              return ListTile(
                leading: CategoryBadge(icono: c.icon, colorHex: c.color, nombre: c.name),
                title: Text(c.name),
                subtitle: existente ? const Text('Ya tiene presupuesto · toca para editarlo') : null,
                onTap: () => Navigator.pop(
                  context,
                  existente ? presupuestos.porCategoria.firstWhere((p) => p.categoryId == c.id) : c,
                ),
              );
            }),
          ],
        ),
      ),
    );
    if (seleccion == null) return;

    if (seleccion is PresupuestoModel) {
      Get.off(() => DetallePresupuestoView(presupuesto: seleccion));
      return;
    }
    setState(() {
      if (seleccion == 'total') {
        _esTotal = true;
        _categoria = null;
      } else {
        _esTotal = false;
        _categoria = seleccion as CategoriaModel;
      }
    });
  }

  Future<void> _guardar() async {
    final monto = double.tryParse(_montoController.text.replaceAll(',', ''));
    if (monto == null || monto <= 0) {
      Get.snackbar('Monto inválido', 'Escribe un monto mayor que cero.');
      return;
    }
    if (!_esTotal && _categoria == null) {
      Get.snackbar('Falta la categoría', 'Elige una categoría o el presupuesto total.');
      return;
    }

    setState(() => _guardando = true);
    final controller = Get.isRegistered<PresupuestosController>()
        ? Get.find<PresupuestosController>()
        : Get.put(PresupuestosController());
    final resultado = await controller.crear(categoriaId: _esTotal ? null : _categoria!.id, monto: monto);
    setState(() => _guardando = false);

    if (resultado.success) {
      Get.back();
      Get.snackbar('Listo', 'Presupuesto creado.');
    } else {
      Get.snackbar('No se pudo crear', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
