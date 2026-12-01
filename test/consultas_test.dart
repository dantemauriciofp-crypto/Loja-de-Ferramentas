import 'dart:convert';

import 'package:clinica_veterinaria_p4/consultas_api.dart';
import 'package:clinica_veterinaria_p4/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _url = Uri.parse('http://10.0.2.2:3000/consultas');

http.Response _listaJson(List<Map<String, Object>> consultas) =>
    http.Response.bytes(utf8.encode(jsonEncode(consultas)), 200);

void main() {
  testWidgets('valida e executa CRUD preservando o ID da API', (tester) async {
    final requisicoes = <String>[];
    final registros = <Map<String, Object>>[];
    final cliente = MockClient((requisicao) async {
      requisicoes.add('${requisicao.method} ${requisicao.url.path}');
      switch (requisicao.method) {
        case 'GET':
          return _listaJson(registros);
        case 'POST':
          final dados = jsonDecode(requisicao.body) as Map<String, dynamic>;
          expect(dados, {'tutor': 'João', 'pet': 'Mel', 'valor': 12.5});
          registros.add({...dados, 'id': 'consulta-8'});
          return http.Response('', 201);
        case 'PUT':
          final dados = jsonDecode(requisicao.body) as Map<String, dynamic>;
          expect(dados, {'tutor': 'João', 'pet': 'Mel', 'valor': 20.0});
          expect(requisicao.url.pathSegments.last, 'consulta-8');
          registros[0] = {...dados, 'id': registros.single['id']!};
          return http.Response('', 204);
        case 'DELETE':
          expect(requisicao.url.pathSegments.last, 'consulta-8');
          registros.clear();
          return http.Response('', 204);
        default:
          fail('Requisição inesperada: ${requisicao.method}');
      }
    });
    addTearDown(cliente.close);

    await tester.pumpWidget(
      ClinicaVeterinariaApp(
        api: ConsultasApi(cliente: cliente, url: _url),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma consulta cadastrada.'), findsOneWidget);

    await tester.tap(find.text('Nova consulta'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), '   ');
    await tester.enterText(campos.at(1), 'Mel');
    await tester.enterText(campos.at(2), 'NaN');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Campo obrigatório.'), findsOneWidget);
    expect(find.text('Informe um valor numérico válido.'), findsOneWidget);
    expect(requisicoes, ['GET /consultas']);

    await tester.enterText(campos.at(0), ' João ');
    await tester.enterText(campos.at(2), '12,50');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Mel'), findsOneWidget);
    expect(find.textContaining('Tutor: João'), findsOneWidget);
    expect(find.textContaining('R\$ 12,50'), findsOneWidget);

    await tester.tap(find.byTooltip('Editar consulta'));
    await tester.pumpAndSettle();
    expect(find.text('João'), findsOneWidget);
    expect(find.text('12,5'), findsOneWidget);
    await tester.enterText(campos.at(2), '20.00');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Mel'), findsOneWidget);
    expect(find.textContaining('R\$ 20,00'), findsOneWidget);

    await tester.tap(find.byTooltip('Excluir consulta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Mel'), findsOneWidget);
    expect(requisicoes.where((item) => item.startsWith('DELETE')), isEmpty);

    await tester.tap(find.byTooltip('Excluir consulta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma consulta cadastrada.'), findsOneWidget);
    expect(requisicoes, [
      'GET /consultas',
      'POST /consultas',
      'GET /consultas',
      'PUT /consultas/consulta-8',
      'GET /consultas',
      'DELETE /consultas/consulta-8',
      'GET /consultas',
    ]);
  });

  testWidgets('permite recarregar a lista após falha da API', (tester) async {
    var chamadas = 0;
    final cliente = MockClient((requisicao) async {
      expect(requisicao.method, 'GET');
      if (++chamadas == 1) return http.Response('', 503);
      return _listaJson([
        {'id': 8, 'tutor': 'Ana', 'pet': 'Pingo', 'valor': 15},
      ]);
    });
    addTearDown(cliente.close);

    await tester.pumpWidget(
      ClinicaVeterinariaApp(
        api: ConsultasApi(cliente: cliente, url: _url),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('HTTP 503'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.text('Pingo'), findsOneWidget);
    expect(find.textContaining('R\$ 15,00'), findsOneWidget);
  });
}
