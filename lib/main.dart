import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bolsillohn/components/auth/controllers/auth_controller.dart';
import 'package:bolsillohn/components/auth/views/splash_view.dart';
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/tema.dart';
import 'package:bolsillohn/components/utils/tema_modo.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GoogleSignIn.instance.initialize(serverClientId: googleServerClientId);
  Get.put(SessionController(), permanent: true);
  Get.put(AuthController(), permanent: true);

  final prefs = await SharedPreferences.getInstance();
  final modoInicial = temaModoDesdeTexto(prefs.getString(prefThemeMode));

  runApp(MyApp(modoInicial: modoInicial));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.modoInicial = ThemeMode.system});

  final ThemeMode modoInicial;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'BolsilloHN',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: modoInicial,
      home: const SplashView(),
    );
  }
}
