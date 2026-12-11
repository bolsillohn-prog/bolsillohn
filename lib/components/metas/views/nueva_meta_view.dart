import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/metas/controllers/metas_controller.dart';
import 'package:bolsillohn/components/metas/models/meta_model.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/miles_input_formatter.dart';

class NuevaMetaView extends StatefulWidget {
  const NuevaMetaView({super.key, this.editar});

  final MetaModel? editar;

  @override
  State<NuevaMetaView> createState() => _NuevaMetaViewState();
}

class _NuevaMetaViewState extends State<NuevaMetaView> {
  final _nombreController = TextEditingController();
  final _montoController = TextEditingController();
  DateTime _fecha = DateTime.now().add(const Duration(days: 180));
  bool _guardando = false;

  bool get _esEdicion => widget.editar != null;

  @override
  void initState() {
    super.initState();
    final m = widget.editar;
    if (m != null) {
      _nombreController.text = m.name;
      _montoController.text = Formatters.montoEditable(m.targetAmount);
      _fecha = m.targetDate ?? _fecha;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final monto = double.tryParse(_montoController.text.replaceAll(',', '')) ?? 0;
    final meses = _mesesRestantes();
    final sugerido = monto > 0 && meses > 0 ? monto / meses : 0;

    return Scaffold(
      appBar: AppBar(title: Text(_esEdicion ? 'Editar meta' : 'Nueva meta')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            AppTextField(
              controller: _nombreController,
              label: 'Nombre de la meta',
              hint: 'Ej. Laptop nueva',
              capitalizacion: TextCapitalization.sentences,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _montoController,
              label: 'Monto objetivo',
              hint: 'L 0.00',
              teclado: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [MilesInputFormatter()],
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            const Text('Fecha límite', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _elegirFecha,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor, width: 1.4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(Formatters.dateMedium(_fecha))),
                  ],
                ),
              ),
            ),
            if (sugerido > 0) ...[
              const SizedBox(height: 16),
              Text.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 12.5),
                  children: [
                    const TextSpan(text: 'Necesitas ahorrar '),
                    TextSpan(
                      text: Formatters.money(sugerido, decimals: false),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' al mes para llegar a tiempo.'),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            AppButton(texto: _esEdicion ? 'Guardar cambios' : 'Crear meta', cargando: _guardando, onPressed: _guardar),
          ],
        ),
      ),
    );
  }

  int _mesesRestantes() {
    final hoy = DateTime.now();
    var meses = (_fecha.year - hoy.year) * 12 + (_fecha.month - hoy.month);
    if (_fecha.day < hoy.day) meses -= 1;
    return meses < 1 ? 1 : meses;
  }

  Future<void> _elegirFecha() async {
    final seleccion = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (seleccion != null) setState(() => _fecha = seleccion);
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    final monto = double.tryParse(_montoController.text.replaceAll(',', ''));
    if (nombre.isEmpty) {
      Get.snackbar('Falta el nombre', 'Escribe un nombre para tu meta.');
      return;
    }
    if (monto == null || monto <= 0) {
      Get.snackbar('Monto inválido', 'Escribe un monto objetivo mayor que cero.');
      return;
    }

    setState(() => _guardando = true);
    final controller = Get.isRegistered<MetasController>() ? Get.find<MetasController>() : Get.put(MetasController());
    final resultado = _esEdicion
        ? await controller.editar(widget.editar!.id, nombre: nombre, montoObjetivo: monto, fechaObjetivo: _fecha)
        : await controller.crear(nombre: nombre, montoObjetivo: monto, fechaObjetivo: _fecha);
    setState(() => _guardando = false);

    if (resultado.success) {
      Get.back();
      Get.snackbar('Listo', _esEdicion ? 'Cambios guardados.' : 'Meta creada.');
    } else {
      Get.snackbar('No se pudo guardar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
