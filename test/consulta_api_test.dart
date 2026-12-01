import 'dart:async';
import 'dart:convert';

import 'package:clinica_veterinaria/models/consulta.dart';
import 'package:clinica_veterinaria/services/consulta_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const baseUrl = 'http://localhost:3000/consultas';
  const consulta = Consulta(
    id: 'abc-7',
    tutor: 'João',
    pet: 'Mel',
    valor: 120.5,
  );

  test('GET decodifica UTF-8, double e ids numéricos ou textuais', () async {
    final api = ConsultaApi(
      baseUrl: baseUrl,
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), baseUrl);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {'id': 7, 'tutor': 'João', 'pet': 'Mel', 'valor': 120.5},
              {'id': 'abc-7', 'tutor': 'Lúcia', 'pet': 'Thor', 'valor': 80},
            ]),
          ),
          200,
        );
      }),
    );
    final lista = await api.listar();
    expect(lista[0].tutor, 'João');
    expect(lista[0].id, 7);
    expect(lista[1].id, 'abc-7');
    expect(lista[1].valor, 80.0);
  });

  test(
    'POST envia os três campos em JSON com valor numérico e sem id',
    () async {
      final api = ConsultaApi(
        baseUrl: baseUrl,
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.toString(), baseUrl);
          expect(request.headers['content-type'], contains('application/json'));
          final body = jsonDecode(utf8.decode(request.bodyBytes));
          expect(body, {'tutor': 'João', 'pet': 'Mel', 'valor': 120.5});
          expect(body['valor'], isA<num>());
          return http.Response('', 201);
        }),
      );
      await api.cadastrar(consulta);
    },
  );

  test('PUT preserva o id retornado pela API na URL', () async {
    final api = ConsultaApi(
      baseUrl: '$baseUrl/',
      client: MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.toString(), '$baseUrl/abc-7');
        expect(jsonDecode(request.body)['valor'], 120.5);
        return http.Response('', 204);
      }),
    );
    await api.atualizar(consulta);
  });

  test(
    'DELETE aceita 204 sem corpo e codifica o id como um segmento',
    () async {
      final api = ConsultaApi(
        baseUrl: baseUrl,
        client: MockClient((request) async {
          expect(request.method, 'DELETE');
          expect(request.url.toString(), '$baseUrl/a%2Fb');
          return http.Response('', 204);
        }),
      );
      await api.excluir('a/b');
    },
  );

  test('PUT sem id falha antes de enviar a requisição', () async {
    var chamadas = 0;
    final api = ConsultaApi(
      client: MockClient((request) async {
        chamadas++;
        return http.Response('', 200);
      }),
    );
    await expectLater(
      api.atualizar(const Consulta(tutor: 'Ana', pet: 'Mel', valor: 10)),
      throwsA(isA<ApiException>()),
    );
    expect(chamadas, 0);
  });

  for (final body in ['texto inválido', '{}', '[{"tutor":"Ana"}]']) {
    test('GET rejeita resposta fora do contrato: $body', () async {
      final api = ConsultaApi(
        client: MockClient((request) async => http.Response(body, 200)),
      );
      await expectLater(api.listar(), throwsA(isA<ApiException>()));
    });
  }

  test('HTTP de erro inclui status e mensagem da API', () async {
    final api = ConsultaApi(
      client: MockClient((request) async {
        return http.Response('{"message":"Consulta inexistente"}', 404);
      }),
    );
    await expectLater(
      api.excluir(7),
      throwsA(
        isA<ApiException>()
            .having((erro) => erro.mensagem, 'mensagem', contains('HTTP 404'))
            .having(
              (erro) => erro.mensagem,
              'detalhe',
              contains('Consulta inexistente'),
            ),
      ),
    );
  });

  test('erro de rede produz mensagem compreensível', () async {
    final api = ConsultaApi(
      client: MockClient((request) async {
        throw http.ClientException('Connection refused');
      }),
    );
    await expectLater(
      api.listar(),
      throwsA(
        isA<ApiException>().having(
          (erro) => erro.mensagem,
          'mensagem',
          contains('conectar à API'),
        ),
      ),
    );
  });

  test(
    'timeout informa que é necessário atualizar antes de tentar novamente',
    () async {
      final api = ConsultaApi(
        timeout: const Duration(milliseconds: 1),
        client: MockClient((request) => Completer<http.Response>().future),
      );
      await expectLater(
        api.listar(),
        throwsA(
          isA<ApiException>().having(
            (erro) => erro.mensagem,
            'mensagem',
            contains('Atualize a lista'),
          ),
        ),
      );
    },
  );
}
