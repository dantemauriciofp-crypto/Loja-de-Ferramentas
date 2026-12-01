// Compatibilidade com versões do Flutter que mantêm Material no próprio SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'screens/consultas_page.dart';
import 'services/consulta_api.dart';

void main() => runApp(const ClinicaVeterinariaApp());

class ClinicaVeterinariaApp extends StatelessWidget {
  const ClinicaVeterinariaApp({super.key, this.api});

  final ConsultaApi? api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clínica Veterinária',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF17645C)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: ConsultasPage(api: api),
    );
  }
}
