// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'consulta.dart';
import 'consulta_form_page.dart';
import 'consultas_api.dart';

class ConsultasPage extends StatefulWidget {
  const ConsultasPage({super.key, required this.api});

  final ConsultasApi api;

  @override
  State<ConsultasPage> createState() => _ConsultasPageState();
}

class _ConsultasPageState extends State<ConsultasPage> {
  List<Consulta> _consultas = [];
  bool _carregando = true;
  bool _excluindo = false;
  String? _erro;

  bool get _ocupada => _carregando || _excluindo;

  @override
  void initState() {
    super.initState();
    _carregarConsultas();
  }

  Future<void> _carregarConsultas() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final consultas = await widget.api.listar();
      if (mounted) setState(() => _consultas = consultas);
    } on FalhaApi catch (falha) {
      if (mounted) {
        setState(
          () => _erro = 'Falha ao carregar consultas. ${falha.mensagem}',
        );
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _abrirFormulario([Consulta? consulta]) async {
    final salvou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ConsultaFormPage(api: widget.api, consulta: consulta),
      ),
    );
    if (!mounted || salvou != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          consulta == null ? 'Consulta cadastrada.' : 'Consulta atualizada.',
        ),
      ),
    );
    await _carregarConsultas();
  }

  Future<void> _excluirConsulta(Consulta consulta) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir consulta?'),
        content: Text('Excluir a consulta de ${consulta.pet}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (!mounted || confirmou != true) return;

    setState(() => _excluindo = true);
    try {
      await widget.api.excluir(consulta.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Consulta excluída.')));
      await _carregarConsultas();
    } on FalhaApi catch (falha) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falha ao excluir. ${falha.mensagem}')),
      );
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
            onPressed: _ocupada ? null : _carregarConsultas,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Text(
                    'Consultas',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                if (_excluindo && !_carregando) const LinearProgressIndicator(),
                Expanded(child: _conteudo()),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ocupada ? null : () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nova consulta'),
      ),
    );
  }

  Widget _conteudo() {
    if (_carregando) {
      return const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Carregando consultas',
        ),
      );
    }

    final erro = _erro;
    if (erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(erro, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: _carregarConsultas,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (_consultas.isEmpty) {
      return const Center(child: Text('Nenhuma consulta cadastrada.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: _consultas.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final consulta = _consultas[index];
        final valor = consulta.valor.toStringAsFixed(2).replaceAll('.', ',');
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.pets_outlined)),
            title: Text(consulta.pet),
            subtitle: Text('Tutor: ${consulta.tutor}\nValor: R\$ $valor'),
            isThreeLine: true,
            onTap: _ocupada ? null : () => _abrirFormulario(consulta),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Editar consulta',
                  onPressed: _ocupada ? null : () => _abrirFormulario(consulta),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Excluir consulta',
                  onPressed: _ocupada ? null : () => _excluirConsulta(consulta),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
