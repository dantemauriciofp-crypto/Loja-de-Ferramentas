import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'consulta.dart';

class FalhaApi implements Exception {
  const FalhaApi(this.mensagem);

  final String mensagem;
}

class ConsultasApi {
  const ConsultasApi({required http.Client cliente, required Uri url})
    : _cliente = cliente,
      _url = url;

  final http.Client _cliente;
  final Uri _url;

  static const _cabecalhosJson = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=utf-8',
  };

  Future<List<Consulta>> listar() async {
    final resposta = await _enviar(
      _cliente.get(_url, headers: const {'Accept': 'application/json'}),
    );

    try {
      final json = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (json is! List) throw const FormatException();
      return json.map(Consulta.fromJson).toList();
    } on FormatException {
      throw const FalhaApi('A API retornou uma lista de consultas inválida.');
    }
  }

  Future<void> cadastrar({
    required String tutor,
    required String pet,
    required double valor,
  }) async {
    await _enviar(
      _cliente.post(
        _url,
        headers: _cabecalhosJson,
        body: _dadosDaConsulta(tutor, pet, valor),
      ),
    );
  }

  Future<void> atualizar(
    String id, {
    required String tutor,
    required String pet,
    required double valor,
  }) async {
    await _enviar(
      _cliente.put(
        _urlDaConsulta(id),
        headers: _cabecalhosJson,
        body: _dadosDaConsulta(tutor, pet, valor),
      ),
    );
  }

  Future<void> excluir(String id) async {
    await _enviar(_cliente.delete(_urlDaConsulta(id)));
  }

  Uri _urlDaConsulta(String id) {
    final segmentos = _url.pathSegments.toList();
    if (segmentos.isNotEmpty && segmentos.last.isEmpty) {
      segmentos.removeLast();
    }
    return _url.replace(pathSegments: [...segmentos, id]);
  }

  String _dadosDaConsulta(String tutor, String pet, double valor) {
    return jsonEncode({'tutor': tutor, 'pet': pet, 'valor': valor});
  }

  Future<http.Response> _enviar(Future<http.Response> requisicao) async {
    try {
      final resposta = await requisicao.timeout(const Duration(seconds: 10));
      if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
        throw FalhaApi('A API respondeu com HTTP ${resposta.statusCode}.');
      }
      return resposta;
    } on TimeoutException {
      throw const FalhaApi('A API demorou a responder.');
    } on http.ClientException {
      throw const FalhaApi('Confira o endereço e se a API está em execução.');
    }
  }
}
