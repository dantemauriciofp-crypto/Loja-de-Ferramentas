import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/consulta.dart';

class ApiException implements Exception {
  const ApiException(this.mensagem);
  final String mensagem;

  @override
  String toString() => mensagem;
}

class ConsultaApi {
  ConsultaApi({
    String baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://10.0.2.2:3000/consultas',
    ),
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _baseUri = Uri.parse(baseUrl.replaceFirst(RegExp(r'/+$'), '')),
       _client = client ?? http.Client(),
       _ownsClient = client == null {
    if (!['http', 'https'].contains(_baseUri.scheme) || _baseUri.host.isEmpty) {
      throw ArgumentError(
        'API_BASE_URL deve ser uma URL HTTP ou HTTPS válida.',
      );
    }
  }

  final Uri _baseUri;
  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;
  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
  };

  Uri _itemUri(Object? id) {
    if (id == null || id.toString().trim().isEmpty) {
      throw const ApiException('A consulta não possui um id válido.');
    }
    return _baseUri.replace(
      pathSegments: [..._baseUri.pathSegments, id.toString()],
    );
  }

  Future<http.Response> _executar(
    Future<http.Response> Function() requisicao,
  ) async {
    late final http.Response resposta;
    try {
      resposta = await requisicao().timeout(timeout);
    } on TimeoutException {
      throw const ApiException(
        'A API demorou para responder. Atualize a lista antes de tentar novamente.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Não foi possível conectar à API. Verifique a conexão e o endereço do servidor.',
      );
    }
    if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
      var detalhe = '';
      try {
        final body = jsonDecode(utf8.decode(resposta.bodyBytes));
        if (body is Map) {
          final mensagem = body['message'] ?? body['mensagem'];
          if (mensagem is String && mensagem.trim().isNotEmpty) {
            detalhe = ': $mensagem';
          }
        }
      } on FormatException {
        // A resposta de erro nem sempre é JSON.
      }
      throw ApiException('Erro da API (HTTP ${resposta.statusCode})$detalhe.');
    }
    return resposta;
  }

  Future<List<Consulta>> listar() async {
    final resposta = await _executar(
      () => _client.get(_baseUri, headers: _headers),
    );
    try {
      final json = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (json is! List) throw const FormatException();
      return json.map((item) {
        if (item is! Map<String, dynamic>) throw const FormatException();
        return Consulta.fromJson(item);
      }).toList();
    } on FormatException {
      throw const ApiException(
        'A API retornou dados inválidos. Esperada uma lista com id, tutor, pet e valor.',
      );
    }
  }

  Future<void> cadastrar(Consulta consulta) async {
    await _executar(
      () => _client.post(
        _baseUri,
        headers: _headers,
        body: jsonEncode(consulta.toJson()),
      ),
    );
  }

  Future<void> atualizar(Consulta consulta) async {
    final uri = _itemUri(consulta.id);
    await _executar(
      () => _client.put(
        uri,
        headers: _headers,
        body: jsonEncode(consulta.toJson()),
      ),
    );
  }

  Future<void> excluir(Object id) async {
    final uri = _itemUri(id);
    await _executar(() => _client.delete(uri, headers: _headers));
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
