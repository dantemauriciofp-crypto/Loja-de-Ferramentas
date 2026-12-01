import 'package:flutter/foundation.dart';
// Compatível com versões do Flutter anteriores à separação do Material.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'consultas_api.dart';
import 'consultas_page.dart';

void main() {
  const urlConfigurada = String.fromEnvironment('CONSULTAS_API_URL');
  final urlPadrao = defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:3000/consultas'
      : 'http://localhost:3000/consultas';

  runApp(
    ClinicaVeterinariaApp(
      api: ConsultasApi(
        cliente: http.Client(),
        url: Uri.parse(urlConfigurada.isEmpty ? urlPadrao : urlConfigurada),
      ),
    ),
  );
}

class ClinicaVeterinariaApp extends StatelessWidget {
  const ClinicaVeterinariaApp({super.key, required this.api});

  final ConsultasApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clínica Veterinária',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B5B)),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: ConsultasPage(api: api),
    );
  }
}
