import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/catalogo/models/categoria_model.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/utils/iconos_categoria.dart';

// Iconos y colores que la persona puede elegir al crear o editar una
// categoria propia.
const _iconosElegibles = [
  'food',
  'car',
  'home',
  'bolt',
  'heart',
  'game',
  'book',
  'bag',
  'gift',
  'coffee',
  'pet',
  'brief',
  'dollar',
  'plane',
  'phone',
  'tag',
];

const _coloresElegibles = [
  '#334155',
  '#64748B',
  '#14B8A6',
  '#FF7A45',
  '#F5B70A',
  '#EC4899',
  '#0E73D9',
  '#0E8F64',
];

// Abre el formulario para crear una categoria nueva o editar una propia.
// Devuelve true si se guardo o elimino algo (para refrescar quien llamo).
Future<bool?> mostrarFormularioCategoria(
  BuildContext context, {
  required String kind,
  CategoriaModel? editar,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _CategoriaFormSheet(kind: kind, editar: editar),
  );
}

class _CategoriaFormSheet extends StatefulWidget {
  const _CategoriaFormSheet({required this.kind, this.editar});

  final String kind;
  final CategoriaModel? editar;

  @override
  State<_CategoriaFormSheet> createState() => _CategoriaFormSheetState();
}

class _CategoriaFormSheetState extends State<_CategoriaFormSheet> {
  late final _nombreController = TextEditingController(
    text: widget.editar?.name ?? '',
  );
  late String _icono = widget.editar?.icon ?? _iconosElegibles.first;
  late String _color = widget.editar?.color ?? _coloresElegibles.first;
  bool _guardando = false;

  bool get _esEdicion => widget.editar != null;

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _esEdicion ? 'Editar categoría' : 'Nueva categoría',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _nombreController,
              label: 'Nombre',
              hint: 'Ej. Suscripciones',
            ),
            const SizedBox(height: 16),
            const Text(
              'Ícono',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _iconosElegibles.map((clave) {
                final activo = clave == _icono;
                final color = IconosCategoria.color(_color);
                return GestureDetector(
                  onTap: () => setState(() => _icono = clave),
                  child: Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: activo ? .22 : .1),
                      borderRadius: BorderRadius.circular(14),
                      border: activo
                          ? Border.all(color: color, width: 1.6)
                          : null,
                    ),
                    child: Icon(
                      IconosCategoria.icono(clave),
                      color: color,
                      size: 20,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Color',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _coloresElegibles.map((hex) {
                final activo = hex == _color;
                final color = IconosCategoria.color(hex);
                return GestureDetector(
                  onTap: () => setState(() => _color = hex),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: activo
                          ? Border.all(color: Colors.white, width: 2.5)
                          : null,
                      boxShadow: activo
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: .6),
                                blurRadius: 6,
                              ),
                            ]
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            AppButton(
              texto: _esEdicion ? 'Guardar cambios' : 'Crear categoría',
              cargando: _guardando,
              onPressed: _guardar,
            ),
            if (_esEdicion) ...[
              const SizedBox(height: 10),
              AppButton(
                texto: 'Eliminar categoría',
                kind: AppButtonKind.contorno,
                onPressed: _guardando ? null : _confirmarEliminar,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    if (nombre.isEmpty) {
      Get.snackbar('Falta el nombre', 'Escribe un nombre para la categoría.');
      return;
    }
    setState(() => _guardando = true);
    final controller = Get.find<CatalogoController>();
    final resultado = _esEdicion
        ? await controller.editarCategoria(
            widget.editar!.id,
            name: nombre,
            icon: _icono,
            color: _color,
          )
        : await controller.crearCategoria(
            name: nombre,
            kind: widget.kind,
            icon: _icono,
            color: _color,
          );
    if (!mounted) return;
    setState(() => _guardando = false);

    if (resultado.success) {
      Navigator.pop(context, true);
    } else {
      Get.snackbar(
        'No se pudo guardar',
        resultado.error?.message ?? 'Inténtalo de nuevo.',
      );
    }
  }

  Future<void> _confirmarEliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar categoría?'),
        content: const Text(
          'Si ya tiene movimientos, se archivará para conservar el historial.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() => _guardando = true);
    final resultado = await Get.find<CatalogoController>().eliminarCategoria(
      widget.editar!.id,
    );
    if (!mounted) return;
    setState(() => _guardando = false);

    if (resultado.success) {
      Navigator.pop(context, true);
    } else {
      Get.snackbar(
        'No se pudo eliminar',
        resultado.error?.message ?? 'Inténtalo de nuevo.',
      );
    }
  }
}
