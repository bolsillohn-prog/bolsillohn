import 'package:get/get.dart';

// Indice de la pestaña activa en la barra inferior: 0 Inicio, 1 Movimientos,
// 2 Reportes, 3 Más. El botón central "+" no es una pestaña: abre el
// formulario de nuevo movimiento encima de la pantalla actual.
class NavController extends GetxController {
  final RxInt pestanaActual = 0.obs;

  void cambiarPestana(int indice) => pestanaActual.value = indice;
}
