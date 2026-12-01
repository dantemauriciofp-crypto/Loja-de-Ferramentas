// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/consulta.dart';
import '../services/consulta_api.dart';

class ConsultaFormPage extends StatefulWidget {
  const ConsultaFormPage({super.key, required this.api, this.consulta});

  final ConsultaApi api;
  final Consulta? consulta;

  @override
  State<ConsultaFormPage> createState() => _ConsultaFormPageState();
}

class _ConsultaFormPageState extends State<ConsultaFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _tutor = TextEditingController(text: widget.consulta?.tutor);
  late final _pet = TextEditingController(text: widget.consulta?.pet);
  late final _valor = TextEditingController(
    text: widget.consulta?.valor.toStringAsFixed(2).replaceAll('.', ','),
  );
  bool _salvando = false;
  String? _erro;

  @override
  void dispose() {
    _tutor.dispose();
    _pet.dispose();
    _valor.dispose();
    super.dispose();
  }

  String? _obrigatorio(String? texto) {
    return texto == null || texto.trim().isEmpty
        ? 'Preencha este campo.'
        : null;
  }

  String? _validarValor(String? texto) {
    final obrigatorio = _obrigatorio(texto);
    if (obrigatorio != null) return obrigatorio;
    final normalizado = texto!.trim().replaceAll(',', '.');
    final numero = double.tryParse(normalizado);
    if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(normalizado) ||
        numero == null ||
        !numero.isFinite ||
        numero < 0) {
      return 'Informe um valor válido, como 120,50 (sem separador de milhar).';
    }
    return null;
  }

  Future<void> _salvar() async {
    if (_salvando || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final consulta = Consulta(
      id: widget.consulta?.id,
      tutor: _tutor.text.trim(),
      pet: _pet.text.trim(),
      valor: double.parse(_valor.text.trim().replaceAll(',', '.')),
    );
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      if (widget.consulta == null) {
        await widget.api.cadastrar(consulta);
      } else {
        await widget.api.atualizar(consulta);
      }
      if (!mounted) return;
      // A tela anterior fará um novo GET somente após sucesso na API.
      Navigator.of(context).pop(true);
    } on ApiException catch (erro) {
      if (mounted) setState(() => _erro = erro.mensagem);
    } catch (_) {
      if (mounted) {
        setState(() => _erro = 'Não foi possível salvar. Tente novamente.');
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.consulta != null;
    return PopScope(
      canPop: !_salvando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(editando ? 'Editar consulta' : 'Nova consulta'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        editando
                            ? 'Atualize os dados da consulta'
                            : 'Dados da consulta',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        key: const ValueKey('tutor'),
                        controller: _tutor,
                        enabled: !_salvando,
                        decoration: const InputDecoration(labelText: 'Tutor'),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: _obrigatorio,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const ValueKey('pet'),
                        controller: _pet,
                        enabled: !_salvando,
                        decoration: const InputDecoration(labelText: 'Pet'),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: _obrigatorio,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const ValueKey('valor'),
                        controller: _valor,
                        enabled: !_salvando,
                        decoration: const InputDecoration(
                          labelText: 'Valor',
                          prefixText: 'R\$ ',
                          hintText: '120,50',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _salvar(),
                        validator: _validarValor,
                      ),
                      if (_erro != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _erro!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _salvando ? null : _salvar,
                        icon: _salvando
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _salvando ? 'Salvando...' : 'Salvar consulta',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _salvando
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
