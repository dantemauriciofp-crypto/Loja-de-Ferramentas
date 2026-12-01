import 'package:material_ui/material_ui.dart';

import '../modelos/registro_peca.dart';

class FormularioPeca extends StatefulWidget {
  const FormularioPeca({super.key, this.registro});

  final RegistroPeca? registro;

  @override
  State<FormularioPeca> createState() => _FormularioPecaState();
}

class _FormularioPecaState extends State<FormularioPeca> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _peca;
  late final TextEditingController _tecido;
  late final TextEditingController _cliente;

  @override
  void initState() {
    super.initState();
    final registro = widget.registro;
    _peca = TextEditingController(text: registro?.peca);
    _tecido = TextEditingController(text: registro?.tecido);
    _cliente = TextEditingController(text: registro?.cliente);
  }

  @override
  void dispose() {
    _peca.dispose();
    _tecido.dispose();
    _cliente.dispose();
    super.dispose();
  }

  String? _validarObrigatorio(String? valor) {
    return (valor ?? '').trim().isEmpty ? 'Preencha este campo.' : null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      RegistroPeca(
        peca: _peca.text.trim(),
        tecido: _tecido.text.trim(),
        cliente: _cliente.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.registro == null ? 'Nova peça' : 'Editar peça'),
        backgroundColor: cores.surfaceContainerLow,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  const Text('Todos os campos são obrigatórios.'),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _peca,
                    decoration: const InputDecoration(
                      labelText: 'Peça',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.checkroom_outlined),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    validator: _validarObrigatorio,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _tecido,
                    decoration: const InputDecoration(
                      labelText: 'Tecido',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.layers_outlined),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    validator: _validarObrigatorio,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cliente,
                    decoration: const InputDecoration(
                      labelText: 'Cliente',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _salvar(),
                    validator: _validarObrigatorio,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _salvar,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Salvar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
