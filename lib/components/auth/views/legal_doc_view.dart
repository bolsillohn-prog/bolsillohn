import 'package:flutter/material.dart';
import 'package:bolsillohn/components/shared/api_client.dart';
import 'package:bolsillohn/components/utils/constantes.dart';

// Muestra el aviso de privacidad o los terminos y condiciones que publica

class LegalDocView extends StatelessWidget {
  const LegalDocView({super.key, required this.documento, required this.titulo});

  final String documento;
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: SafeArea(
        child: FutureBuilder(
          future: ApiClient().get(endpointLegalDoc(documento), auth: false),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final resultado = snapshot.data;
            if (resultado == null || !resultado.success || resultado.data is! Map<String, dynamic>) {
              return const Center(child: Text('No se pudo cargar el documento.'));
            }
            final data = resultado.data as Map<String, dynamic>;
            final contenido = data['content']?.toString() ?? data['body']?.toString() ?? '';
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Text(contenido.isEmpty ? 'Sin contenido disponible.' : contenido),
            );
          },
        ),
      ),
    );
  }
}
