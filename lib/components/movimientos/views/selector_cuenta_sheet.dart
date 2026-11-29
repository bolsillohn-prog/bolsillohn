import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/catalogo/controllers/catalogo_controller.dart';
import 'package:bolsillohn/components/cuentas/models/cuenta_model.dart';
import 'package:bolsillohn/components/shared/widgets/category_badge.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

Future<CuentaModel?> mostrarSelectorCuenta(BuildContext context, {String? excluirId}) {
  final cuentas = Get.find<CatalogoController>().cuentasActivas.where((c) => c.id != excluirId).toList();
  return showModalBottomSheet<CuentaModel>(
    context: context,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cuenta', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ...cuentas.map((c) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CategoryBadge(icono: c.icon, colorHex: c.color),
                title: Text(c.name),
                trailing: Text(Formatters.money(c.currentBalance)),
                onTap: () => Navigator.pop(context, c),
              )),
        ],
      ),
    ),
  );
}
