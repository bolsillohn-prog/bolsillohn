import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/shared/widgets/app_text_field.dart';
import 'package:bolsillohn/components/shared/widgets/tarjeta_lista.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/formatters.dart';

class PerfilView extends StatefulWidget {
  const PerfilView({super.key});

  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  late final TextEditingController _nombreController;
  late int _diaCorte;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final usuario = Get.find<SessionController>().user.value;
    _nombreController = TextEditingController(text: usuario?.fullName ?? '');
    _diaCorte = usuario?.cutoffDay ?? 1;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = Get.find<SessionController>().user.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            Center(
              child: CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primary,
                child: Text(
                  Formatters.initials(usuario?.fullName ?? ''),
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(controller: _nombreController, label: 'Nombre', capitalizacion: TextCapitalization.words),
            const SizedBox(height: 14),
            AppTextField(
              controller: TextEditingController(text: usuario?.email ?? ''),
              label: 'Correo',
              soloLectura: true,
              hintTexto: 'Correo verificado. No se puede cambiar.',
            ),
            const SizedBox(height: 16),
            TarjetaLista(hijos: [
              InkWell(
                onTap: _elegirDiaCorte,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Día de inicio del mes', style: TextStyle(fontSize: 13))),
                      Text('$_diaCorte', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: const [
                    Expanded(child: Text('Moneda', style: TextStyle(fontSize: 13))),
                    Text('Lempira (L)', style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    const Expanded(child: Text('Acceso con Google', style: TextStyle(fontSize: 13))),
                    Text(
                      usuario?.loginWithGoogle == true ? 'Vinculado' : 'No vinculado',
                      style: TextStyle(fontWeight: FontWeight.w600, color: usuario?.loginWithGoogle == true ? AppColors.ok : null),
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 24),
            AppButton(texto: 'Guardar cambios', cargando: _guardando, onPressed: _guardar),
          ],
        ),
      ),
    );
  }

  Future<void> _elegirDiaCorte() async {
    final seleccion = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: 300,
          child: ListView.builder(
            itemCount: 28,
            itemBuilder: (context, i) => ListTile(
              title: Text('${i + 1}'),
              trailing: _diaCorte == i + 1 ? const Icon(Icons.check_rounded) : null,
              onTap: () => Navigator.pop(context, i + 1),
            ),
          ),
        ),
      ),
    );
    if (seleccion != null) setState(() => _diaCorte = seleccion);
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    if (nombre.isEmpty) {
      Get.snackbar('Falta el nombre', 'Escribe tu nombre.');
      return;
    }
    setState(() => _guardando = true);
    final resultado = await Get.find<AuthController>().actualizarPerfil(fullName: nombre, cutoffDay: _diaCorte);
    setState(() => _guardando = false);

    if (resultado.success) {
      Get.snackbar('Listo', 'Perfil actualizado.');
    } else {
      Get.snackbar('No se pudo guardar', resultado.error?.message ?? 'Inténtalo de nuevo.');
    }
  }
}
