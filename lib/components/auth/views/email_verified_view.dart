import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bolsillohn/components/home/views/home_shell.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class EmailVerifiedView extends StatelessWidget {
  const EmailVerifiedView({super.key});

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
              const Text('¡Correo verificado!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                'Tu cuenta está lista. Empecemos a ordenar tu dinero.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: context.surfaceColors.mutedInk),
              ),
              const SizedBox(height: 28),
              AppButton(texto: 'Continuar', onPressed: () => Get.offAll(() => const HomeShell())),
            ],
          ),
        ),
      ),
    );
  }
}
