// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'consulta.dart';
import 'consultas_api.dart';

class ConsultaFormPage extends StatefulWidget {
  const ConsultaFormPage({super.key, required this.api, this.consulta});

  final ConsultasApi api;
  final Consulta? consulta;

  @override
  State<ConsultaFormPage> createState() => _ConsultaFormPageState();
}

class _ConsultaFormPageState extends State<ConsultaFormPage> {
  final _formulario = GlobalKey<FormState>();
  late final TextEditingController _tutor;
  late final TextEditingController _pet;
  late final TextEditingController _valor;
  bool _salvando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    final consulta = widget.consulta;
    _tutor = TextEditingController(text: consulta?.tutor);
    _pet = TextEditingController(text: consulta?.pet);
    _valor = TextEditingController(
      text: consulta?.valor.toString().replaceAll('.', ','),
    );
  }

  @override
  void dispose() {
    _tutor.dispose();
    _pet.dispose();
    _valor.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_salvando || !_formulario.currentState!.validate()) return;

    final tutor = _tutor.text.trim();
    final pet = _pet.text.trim();
    final valor = _lerValor(_valor.text)!;
    final consulta = widget.consulta;

    setState(() {
      _salvando = true;
      _erro = null;
    });

    try {
      if (consulta == null) {
        await widget.api.cadastrar(tutor: tutor, pet: pet, valor: valor);
      } else {
        await widget.api.atualizar(
          consulta.id,
          tutor: tutor,
          pet: pet,
          valor: valor,
        );
      }

      if (mounted) Navigator.of(context).pop(true);
    } on FalhaApi catch (falha) {
      if (!mounted) return;
      setState(() {
        _salvando = false;
        _erro = 'Falha ao salvar. ${falha.mensagem}';
      });
    }
  }

  String? _validarTexto(String? texto) {
    return texto == null || texto.trim().isEmpty ? 'Campo obrigatório.' : null;
  }

  double? _lerValor(String texto) {
    final valor = double.tryParse(texto.trim().replaceAll(',', '.'));
    return valor != null && valor.isFinite ? valor : null;
  }

  String? _validarValor(String? texto) {
    final valor = texto ?? '';
    return _validarTexto(valor) ??
        (_lerValor(valor) == null ? 'Informe um valor numérico válido.' : null);
  }

  @override
  Widget build(BuildContext context) {
    final erro = _erro;
    final titulo = widget.consulta == null
        ? 'Nova consulta'
        : 'Editar consulta';
    return PopScope(
      canPop: !_salvando,
      child: Scaffold(
        appBar: AppBar(title: Text(titulo)),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formulario,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    TextFormField(
                      controller: _tutor,
                      enabled: !_salvando,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Tutor'),
                      validator: _validarTexto,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pet,
                      enabled: !_salvando,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Pet'),
                      validator: _validarTexto,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _valor,
                      enabled: !_salvando,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Valor',
                        prefixText: 'R\$ ',
                      ),
                      validator: _validarValor,
                    ),
                    if (erro != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          erro,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _salvando ? null : _salvar,
                      child: Text(_salvando ? 'Salvando…' : 'Salvar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
