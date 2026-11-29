import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/catalogo/models/categoria_model.dart';
import 'package:bolsillohn/components/catalogo/views/categoria_form_sheet.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/tema.dart';


class CategoriasView extends StatefulWidget {
  const CategoriasView({super.key});

  @override
  State<CategoriasView> createState() => _CategoriasViewState();
}

class _CategoriasViewState extends State<CategoriasView> {
  int _pestana = 0; // 0 gastos, 1 ingresos

  String get _kind => _pestana == 0 ? 'expense' : 'income';

  @override
  Widget build(BuildContext context) {
    final catalogo = Get.find<CatalogoController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        actions: [
          IconButton(
            onPressed: () async {
              final guardado = await mostrarFormularioCategoria(context, kind: _kind);
              if (guardado == true) setState(() {});
            },
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final lista = _pestana == 0 ? catalogo.categoriasGasto : catalogo.categoriasIngreso;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            children: [
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Gastos')),
                  ButtonSegment(value: 1, label: Text('Ingresos')),
                ],
                selected: {_pestana},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _pestana = s.first),
              ),
              const SizedBox(height: 16),
              TarjetaLista(
                hijos: lista
                    .map((c) => InkWell(
                          onTap: () => _onTap(context, c),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            child: Row(
                              children: [
                                CategoryBadge(icono: c.icon, colorHex: c.color, nombre: c.name),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                ),
                                if (c.isDefault)
                                  Icon(Icons.lock_outline_rounded, size: 16, color: context.surfaceColors.mutedInk)
                                else
                                  Text(
                                    'Personalizada',
                                    style: TextStyle(fontSize: 11.5, color: context.surfaceColors.mutedInk),
                                  ),
                                const SizedBox(width: 6),
                                Icon(Icons.chevron_right_rounded, color: context.surfaceColors.mutedInk),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _onTap(BuildContext context, CategoriaModel categoria) async {
    if (categoria.isDefault) {
      Get.snackbar('Categoría base', 'Las categorías base no se pueden editar ni eliminar.');
      return;
    }
    final guardado = await mostrarFormularioCategoria(context, kind: _kind, editar: categoria);
    if (guardado == true) setState(() {});
  }
}
