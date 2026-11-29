import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/login_view.dart';
import 'package:bolsillohn/components/auth/views/onboarding_view.dart';
import 'package:bolsillohn/components/home/views/home_shell.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/shared/widgets/app_logo.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/constantes.dart';


class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _decidirDestino());
  }

  Future<void> _decidirDestino() async {
    final session = Get.find<SessionController>();
    await session.restoreSession();

    if (session.isAuthenticated) {
      final resultado = await Get.find<AuthController>().fetchProfile();
      if (resultado.success) {
        Get.offAll(() => const HomeShell());
        return;
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final yaVioBienvenida = prefs.getBool(prefOnboardingSeen) ?? false;
    if (yaVioBienvenida) {
      Get.offAll(() => const LoginView());
    } else {
      Get.offAll(() => const OnboardingView());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: AppColors.balanceGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppLogo(tamano: 84, sobreOscuro: true),
            const SizedBox(height: 18),
            const Text(
              'BolsilloHN',
              style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
            const SizedBox(height: 6),
            const Text('Tu dinero, claro y a la mano', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 40),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
