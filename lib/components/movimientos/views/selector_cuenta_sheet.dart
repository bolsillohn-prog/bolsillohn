import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/cuentas/views/nueva_cuenta_view.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';
import 'package:bolsillohn/components/utils/tema.dart';

Future<CuentaModel?> mostrarSelectorCuenta(BuildContext context, {String? excluirId}) {
  return showModalBottomSheet<CuentaModel>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _SelectorCuentaSheet(excluirId: excluirId),
  );
}

class _SelectorCuentaSheet extends StatefulWidget {
  const _SelectorCuentaSheet({this.excluirId});

  final String? excluirId;

  @override
  State<_SelectorCuentaSheet> createState() => _SelectorCuentaSheetState();
}

class _SelectorCuentaSheetState extends State<_SelectorCuentaSheet> {
  @override
  Widget build(BuildContext context) {
    final cuentas = Get.find<CatalogoController>().cuentasActivas.where((c) => c.id != widget.excluirId).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cuenta', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (cuentas.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'Todavía no tienes ninguna cuenta. Crea una para poder registrar movimientos.',
                style: TextStyle(fontSize: 13, color: context.surfaceColors.mutedInk),
              ),
            ),
            const SizedBox(height: 8),
            AppButton(texto: 'Crear cuenta', onPressed: _crearCuenta),
          ] else ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView(
                shrinkWrap: true,
                children: [
                  ...cuentas.map((c) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CategoryBadge(icono: c.icon, colorHex: c.color),
                        title: Text(c.name),
                        trailing: Text(Formatters.money(c.currentBalance)),
                        onTap: () => Navigator.pop(context, c),
                      )),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.softLight,
                      child: Icon(Icons.add, color: AppColors.primary),
                    ),
                    title: const Text('Agregar cuenta', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                    onTap: _crearCuenta,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _crearCuenta() async {
    final cuenta = await Get.to<CuentaModel?>(() => const NuevaCuentaView());
    if (cuenta != null && mounted) Navigator.pop(context, cuenta);
  }
}
