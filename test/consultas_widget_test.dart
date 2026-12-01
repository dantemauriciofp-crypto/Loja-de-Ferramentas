import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:clinica_veterinaria/main.dart';
import 'package:clinica_veterinaria/services/consulta_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class ApiDeTeste {
  final registros = <Map<String, dynamic>>[];
  final chamadas = <String>[];
  bool falharGet = false;
  bool falharPost = false;
  bool falharDelete = false;

  late final api = ConsultaApi(
    baseUrl: 'http://localhost:3000/consultas',
    client: MockClient((request) async {
      chamadas.add('${request.method} ${request.url.path}');
      if (request.method == 'GET') {
        if (falharGet) return http.Response('{}', 500);
        return http.Response.bytes(utf8.encode(jsonEncode(registros)), 200);
      }
      if (request.method == 'POST') {
        if (falharPost) return http.Response('{}', 500);
        registros.add({...jsonDecode(request.body), 'id': 'api-42'});
        return http.Response('', 201);
      }
      if (request.method == 'PUT') {
        final id = request.url.pathSegments.last;
        final index = registros.indexWhere((item) => item['id'] == id);
        if (index < 0) return http.Response('{}', 404);
        registros[index] = {...jsonDecode(request.body), 'id': id};
        return http.Response('', 204);
      }
      if (request.method == 'DELETE') {
        if (falharDelete) return http.Response('{}', 500);
        registros.removeWhere(
          (item) => item['id'] == request.url.pathSegments.last,
        );
        return http.Response('', 204);
      }
      return http.Response('{}', 405);
    }),
  );
}

Future<void> preencher(WidgetTester tester, {String valor = '120,50'}) async {
  await tester.enterText(find.byKey(const ValueKey('tutor')), 'João');
  await tester.enterText(find.byKey(const ValueKey('pet')), 'Mel');
  await tester.enterText(find.byKey(const ValueKey('valor')), valor);
}

void main() {
  testWidgets('CRUD completo atualiza por GET e preserva o id da API', (
    tester,
  ) async {
    final servidor = ApiDeTeste();
    await tester.pumpWidget(ClinicaVeterinariaApp(api: servidor.api));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhuma consulta cadastrada'), findsOneWidget);

    await tester.tap(find.text('Nova consulta'));
    await tester.pumpAndSettle();
    await preencher(tester);
    await tester.tap(find.text('Salvar consulta'));
    await tester.pumpAndSettle();
    expect(find.text('Tutor: João'), findsOneWidget);
    expect(find.text('Pet: Mel'), findsOneWidget);
    expect(find.text('Valor: R\$ 120,50'), findsOneWidget);

    await tester.tap(find.byTooltip('Editar consulta de Mel'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('tutor')))
          .controller!
          .text,
      'João',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('pet')))
          .controller!
          .text,
      'Mel',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('valor')))
          .controller!
          .text,
      '120,50',
    );
    await tester.enterText(find.byKey(const ValueKey('valor')), '150.75');
    await tester.tap(find.text('Salvar consulta'));
    await tester.pumpAndSettle();
    expect(find.text('Valor: R\$ 150,75'), findsOneWidget);
    expect(servidor.registros, hasLength(1));
    expect(servidor.registros.single['id'], 'api-42');

    await tester.tap(find.byTooltip('Excluir consulta de Mel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(servidor.chamadas.where((c) => c.startsWith('DELETE')), isEmpty);

    await tester.tap(find.byTooltip('Excluir consulta de Mel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhuma consulta cadastrada'), findsOneWidget);
    expect(servidor.chamadas, [
      'GET /consultas',
      'POST /consultas',
      'GET /consultas',
      'PUT /consultas/api-42',
      'GET /consultas',
      'DELETE /consultas/api-42',
      'GET /consultas',
    ]);
  });

  testWidgets('valida obrigatórios e valor antes de enviar POST', (
    tester,
  ) async {
    final servidor = ApiDeTeste();
    await tester.pumpWidget(ClinicaVeterinariaApp(api: servidor.api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nova consulta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar consulta'));
    await tester.pumpAndSettle();
    expect(find.text('Preencha este campo.'), findsNWidgets(3));
    for (final invalido in ['-1', 'NaN', 'abc', 'Infinity', '1,2,3']) {
      await preencher(tester, valor: invalido);
      await tester.tap(find.text('Salvar consulta'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Informe um valor válido'), findsOneWidget);
    }
    expect(servidor.chamadas, ['GET /consultas']);
  });

  testWidgets('falha no POST mantém os dados e permite tentar novamente', (
    tester,
  ) async {
    final servidor = ApiDeTeste()..falharPost = true;
    await tester.pumpWidget(ClinicaVeterinariaApp(api: servidor.api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nova consulta'));
    await tester.pumpAndSettle();
    await preencher(tester);
    await tester.tap(find.text('Salvar consulta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('HTTP 500'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('tutor')))
          .controller!
          .text,
      'João',
    );
    expect(servidor.registros, isEmpty);
    servidor.falharPost = false;
    await tester.tap(find.text('Salvar consulta'));
    await tester.pumpAndSettle();
    expect(find.text('Pet: Mel'), findsOneWidget);
  });

  testWidgets('falha no GET mostra erro e tentar novamente recupera a lista', (
    tester,
  ) async {
    final servidor = ApiDeTeste()..falharGet = true;
    await tester.pumpWidget(ClinicaVeterinariaApp(api: servidor.api));
    await tester.pumpAndSettle();
    expect(find.textContaining('HTTP 500'), findsOneWidget);
    servidor.falharGet = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.textContaining('HTTP 500'), findsNothing);
    expect(find.textContaining('Nenhuma consulta cadastrada'), findsOneWidget);
  });

  testWidgets('falha no DELETE mantém o registro visível', (tester) async {
    final servidor = ApiDeTeste()..falharDelete = true;
    servidor.registros.add({
      'id': 'api-42',
      'tutor': 'João',
      'pet': 'Mel',
      'valor': 120.5,
    });
    await tester.pumpWidget(ClinicaVeterinariaApp(api: servidor.api));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Excluir consulta de Mel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.textContaining('HTTP 500'), findsOneWidget);
    expect(find.text('Pet: Mel'), findsOneWidget);
    expect(servidor.registros, hasLength(1));
  });
}
