import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:bolsillohn/components/shared/session_controller.dart';
import 'package:bolsillohn/components/shared/widgets/section_title.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

// La foto del recibo no tiene URL publica: se descarga con el token de
// sesion (GET /transactions/{id}/receipt/). El backend no siempre marca en
// el JSON del movimiento si tiene recibo o no, asi que en vez de confiar en
// un campo (receipt/has_receipt) esta pieza intenta descargarla directo: si
// el servidor responde con la imagen, se muestra; si no (404 u otro error),
// no se dibuja nada.
Future<Uint8List?> _descargarRecibo(String transaccionId) async {
  try {
    final token = Get.find<SessionController>().accessToken.value;
    final respuesta = await http.get(
      Uri.https(hostApi, endpointTransactionReceipt(transaccionId)),
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
    );
    if (respuesta.statusCode == 200 && respuesta.bodyBytes.isNotEmpty) {
      return respuesta.bodyBytes;
    }
  } catch (_) {
    // Sin recibo o sin conexion: se trata igual, no se muestra la seccion.
  }
  return null;
}

// Seccion "Recibo" del Detalle de movimiento: se oculta por completo si el
// movimiento no tiene foto adjunta.
class SeccionRecibo extends StatefulWidget {
  const SeccionRecibo({super.key, required this.transaccionId});

  final String transaccionId;

  @override
  State<SeccionRecibo> createState() => _SeccionReciboState();
}

class _SeccionReciboState extends State<SeccionRecibo> {
  late final Future<Uint8List?> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = _descargarRecibo(widget.transaccionId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _futuro,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        final bytes = snapshot.data;
        if (bytes == null) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(titulo: 'Recibo'),
            GestureDetector(
              onTap: () => Get.to(() => ReciboPantallaCompleta(bytes: bytes)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  bytes,
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class ReciboPantallaCompleta extends StatelessWidget {
  const ReciboPantallaCompleta({super.key, required this.bytes});

  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Recibo'),
      ),
      body: Center(
        child: InteractiveViewer(child: Image.memory(bytes)),
      ),
    );
  }
}
