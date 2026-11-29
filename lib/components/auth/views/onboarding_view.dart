import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bolsillohn/components/auth/views/login_view.dart';
import 'package:bolsillohn/components/shared/widgets/app_button.dart';
import 'package:bolsillohn/components/utils/colores.dart';
import 'package:bolsillohn/components/utils/constantes.dart';
import 'package:bolsillohn/components/utils/tema.dart';

class _Pagina {
  const _Pagina({required this.icono, required this.titulo, required this.subtitulo});
  final IconData icono;
  final String titulo;
  final String subtitulo;
}

const _paginas = [
  _Pagina(
    icono: Icons.bolt_rounded,
    titulo: 'Anota tus gastos en segundos',
    subtitulo: 'Monto, categoría y cuenta. Sin hojas de cálculo ni recibos arrugados en la cartera.',
  ),
  _Pagina(
    icono: Icons.pie_chart_rounded,
    titulo: 'Presupuestos que te avisan',
    subtitulo: 'Define cuánto quieres gastar por categoría y recibe una alerta antes de llegar al límite.',
  ),
  _Pagina(
    icono: Icons.savings_rounded,
    titulo: 'Ahorra con metas y entiende a dónde va tu dinero',
    subtitulo: 'Reportes sencillos por categoría y por mes, y metas de ahorro con su progreso.',
  ),
];

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _indice = 0;

  Future<void> _terminar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefOnboardingSeen, true);
    Get.offAll(() => const LoginView());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _paginas.length,
                onPageChanged: (i) => setState(() => _indice = i),
                itemBuilder: (context, i) => _paginaVista(context, _paginas[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_paginas.length, (i) {
                final activo = i == _indice;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: activo ? 24 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: activo ? Theme.of(context).colorScheme.primary : context.surfaceColors.border,
                    borderRadius: BorderRadius.circular(9),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
              child: Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: AppButton(
                      texto: 'Omitir',
                      kind: AppButtonKind.contorno,
                      onPressed: _terminar,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      texto: _indice == _paginas.length - 1 ? 'Comenzar' : 'Siguiente',
                      onPressed: () {
                        if (_indice == _paginas.length - 1) {
                          _terminar();
                        } else {
                          _pageController.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paginaVista(BuildContext context, _Pagina pagina) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 300,
          decoration: BoxDecoration(
            color: context.surfaceColors.soft,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
          ),
          child: Center(
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(gradient: AppColors.balanceGradient, shape: BoxShape.circle),
              child: Icon(pagina.icono, color: Colors.white, size: 46),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(26, 28, 26, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pagina.titulo,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.4, height: 1.15),
              ),
              const SizedBox(height: 10),
              Text(
                pagina.subtitulo,
                style: TextStyle(fontSize: 13.5, color: context.surfaceColors.mutedInk, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
