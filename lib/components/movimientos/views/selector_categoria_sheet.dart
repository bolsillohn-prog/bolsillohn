import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/catalogo/models/categoria_model.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/utils/colores.dart';

Future<CategoriaModel?> mostrarSelectorCategoria(BuildContext context, String kind) {
  return showModalBottomSheet<CategoriaModel>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _SelectorCategoriaSheet(kind: kind),
  );
}

class _SelectorCategoriaSheet extends StatefulWidget {
  const _SelectorCategoriaSheet({required this.kind});

  final String kind;

  @override
  State<_SelectorCategoriaSheet> createState() => _SelectorCategoriaSheetState();
}

class _SelectorCategoriaSheetState extends State<_SelectorCategoriaSheet> {
  bool _creando = false;
  final _nombreController = TextEditingController();
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = Get.find<CatalogoController>();
    final lista = widget.kind == 'income' ? catalogo.categoriasIngreso : catalogo.categoriasGasto;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Categoría', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (!_creando) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView(
                shrinkWrap: true,
                children: [
                  ...lista.map((c) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CategoryBadge(icono: c.icon, colorHex: c.color, nombre: c.name),
                        title: Text(c.name),
                        onTap: () => Navigator.pop(context, c),
                      )),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.softLight,
                      child: Icon(Icons.add, color: AppColors.primary),
                    ),
                    title: const Text('Nueva categoría', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                    onTap: () => setState(() => _creando = true),
                  ),
                ],
              ),
            ),
          ] else ...[
            AppTextField(controller: _nombreController, label: 'Nombre', hint: 'Ej. Suscripciones'),
            const SizedBox(height: 16),
            AppButton(
              texto: 'Crear categoría',
              cargando: _guardando,
              onPressed: _crear,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _crear() async {
    final nombre = _nombreController.text.trim();
    if (nombre.isEmpty) return;
    setState(() => _guardando = true);
    final resultado = await Get.find<CatalogoController>().crearCategoria(
      name: nombre,
      kind: widget.kind,
      icon: 'tag',
      color: '#334155',
    );
    if (!mounted) return;
    setState(() => _guardando = false);
    if (resultado.success && resultado.data is Map<String, dynamic>) {
      Navigator.pop(context, CategoriaModel.fromJson(resultado.data));
    } else {
      Get.snackbar('No se pudo crear', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
