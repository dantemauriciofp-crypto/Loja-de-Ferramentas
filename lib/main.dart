import 'package:material_ui/material_ui.dart';

import 'telas/lista_pecas.dart';

void main() => runApp(const AtelieApp());

class AtelieApp extends StatelessWidget {
  const AtelieApp({super.key});

  @override
  Widget build(BuildContext context) {
    final cores = ColorScheme.fromSeed(seedColor: const Color(0xFF743959));

    return MaterialApp(
      title: 'Ateliê de Costura',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: cores,
        scaffoldBackgroundColor: cores.surface,
      ),
      home: const ListaPecas(),
    );
  }
}
