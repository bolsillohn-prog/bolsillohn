import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/login_view.dart';
import 'package:bolsillohn/components/auth/views/onboarding_view.dart';
import 'package:bolsillohn/components/home/views/home_shell.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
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
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: esOscuro ? AppColors.bgDark : Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Image.asset('assets/images/logobolsillo.png'),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.balanceGradient.colors.first),
            ),
          ],
        ),
      ),
    );
  }
}
