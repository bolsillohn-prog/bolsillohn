import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/auth/views/login_view.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class PasswordUpdatedView extends StatelessWidget {
  const PasswordUpdatedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: AppColors.ok.withValues(alpha: .14),
                child: const Icon(Icons.check_rounded, color: AppColors.ok, size: 42),
              ),
              const SizedBox(height: 18),
              const Text('Contraseña actualizada', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                'Ya puedes iniciar sesión con tu nueva contraseña.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: context.surfaceColors.mutedInk),
              ),
              const SizedBox(height: 28),
              AppButton(texto: 'Ir a iniciar sesión', onPressed: () => Get.offAll(() => const LoginView())),
            ],
          ),
        ),
      ),
    );
  }
}
