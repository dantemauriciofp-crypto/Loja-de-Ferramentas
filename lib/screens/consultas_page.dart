// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/consulta.dart';
import '../services/consulta_api.dart';
import 'consulta_form_page.dart';

class ConsultasPage extends StatefulWidget {
  const ConsultasPage({super.key, this.api});
  final ConsultaApi? api;

  @override
  State<ConsultasPage> createState() => _ConsultasPageState();
}

class _ConsultasPageState extends State<ConsultasPage> {
  late final ConsultaApi _api = widget.api ?? ConsultaApi();
  List<Consulta> _consultas = [];
  bool _carregando = false;
  bool _excluindo = false;
  String? _erro;

  bool get _ocupado => _carregando || _excluindo;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    if (widget.api == null) _api.close();
    super.dispose();
  }

  Future<bool> _carregar() async {
    if (_carregando) return false;
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final consultas = await _api.listar();
      if (!mounted) return false;
      setState(() => _consultas = consultas);
      return true;
    } on ApiException catch (erro) {
      if (mounted) setState(() => _erro = erro.mensagem);
      return false;
    } catch (_) {
      if (mounted) {
        setState(() => _erro = 'Não foi possível carregar as consultas.');
      }
      return false;
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _mensagem(String mensagem) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _abrirFormulario([Consulta? consulta]) async {
    if (_ocupado) return;
    final salvo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => ConsultaFormPage(api: _api, consulta: consulta),
      ),
    );
    if (!mounted || salvo != true) return;
    final atualizou = await _carregar();
    if (!mounted) return;
    _mensagem(
      atualizou ? 'Consulta salva com sucesso.' : 'Consulta salva. A lista não foi atualizada; tente atualizar novamente.',
    );
  }

  Future<void> _excluir(Consulta consulta) async {
    if (_ocupado) return;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir consulta?'),
        content: Text(
          'Deseja excluir a consulta de ${consulta.pet}, tutor(a) ${consulta.tutor}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (!mounted || confirmado != true) return;
    setState(() => _excluindo = true);
    try {
      await _api.excluir(consulta.id!);
      if (!mounted) return;
      final atualizou = await _carregar();
      if (!mounted) return;
      _mensagem(
        atualizou ? 'Consulta excluída com sucesso.' : 'Consulta excluída. A lista não foi atualizada; tente atualizar novamente.',
      );
    } on ApiException catch (erro) {
      if (mounted) _mensagem(erro.mensagem);
    } catch (_) {
      if (mounted) _mensagem('Não foi possível excluir a consulta.');
    } finally {
      if (mounted) setState(() => _excluindo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clínica Veterinária'),
        actions: [
          IconButton(
            tooltip: 'Atualizar consultas',
            onPressed: _ocupado ? null : () => _carregar(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.pets,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Consultas',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                              Text('${_consultas.length} registro(s) na lista'),
                            ],
                          ),
                        ],
                      ),
                      FilledButton.icon(
                        onPressed: _ocupado ? null : () => _abrirFormulario(),
                        icon: const Icon(Icons.add),
                        label: const Text('Nova consulta'),
                      ),
                    ],
                  ),
                ),
                if (_ocupado)
                  const LinearProgressIndicator()
                else
                  const SizedBox(height: 4),
                if (_erro != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_erro!),
                            if (_consultas.isNotEmpty)
                              const Text(
                                'Os registros exibidos podem estar desatualizados.',
                              ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: _ocupado ? null : () => _carregar(),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      if (!_ocupado) await _carregar();
                    },
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: _consultas.isEmpty ? 1 : _consultas.length,
                      itemBuilder: (context, index) {
                        if (_consultas.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 48),
                            child: Text(
                              _carregando
                                  ? 'Carregando consultas...'
                                  : _erro != null
                                  ? 'Nenhuma consulta para exibir.'
                                  : 'Nenhuma consulta cadastrada. Toque em Nova consulta.',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        final consulta = _consultas[index];
                        return Card(
                          key: ValueKey('consulta-${consulta.id}'),
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pet: ${consulta.pet}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text('Tutor: ${consulta.tutor}'),
                                Text('Valor: ${consulta.valorFormatado}'),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      tooltip:
                                          'Editar consulta de ${consulta.pet}',
                                      onPressed: _ocupado
                                          ? null
                                          : () => _abrirFormulario(consulta),
                                      icon: const Icon(Icons.edit_outlined),
                                    ),
                                    IconButton(
                                      tooltip:
                                          'Excluir consulta de ${consulta.pet}',
                                      onPressed: _ocupado
                                          ? null
                                          : () => _excluir(consulta),
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
