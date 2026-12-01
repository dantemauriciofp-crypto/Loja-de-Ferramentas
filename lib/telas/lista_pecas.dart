import 'package:material_ui/material_ui.dart';

import '../modelos/registro_peca.dart';
import 'formulario_peca.dart';

class ListaPecas extends StatefulWidget {
  const ListaPecas({super.key});

  @override
  State<ListaPecas> createState() => _ListaPecasState();
}

class _ListaPecasState extends State<ListaPecas> {
  final List<RegistroPeca> _registros = [];

  Future<void> _abrirFormulario([RegistroPeca? original]) async {
    final registro = await Navigator.of(context).push<RegistroPeca>(
      MaterialPageRoute(builder: (_) => FormularioPeca(registro: original)),
    );
    if (!mounted || registro == null) return;

    if (original == null) {
      setState(() => _registros.insert(0, registro));
      _mostrarAviso('Peça cadastrada.');
      return;
    }

    final indice = _registros.indexOf(original);
    if (indice == -1) return;

    setState(() => _registros[indice] = registro);
    _mostrarAviso('Peça atualizada.');
  }

  Future<void> _excluirPeca(RegistroPeca registro) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        title: const Text('Excluir peça?'),
        content: Text('Remover “${registro.peca}” da lista?'),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contextoDialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contextoDialogo).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (!mounted || confirmou != true || !_registros.contains(registro)) return;

    setState(() => _registros.remove(registro));
    _mostrarAviso('Peça excluída.');
  }

  void _mostrarAviso(String mensagem) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ateliê de Costura'),
        backgroundColor: cores.surfaceContainerLow,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () => _abrirFormulario(),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Nova peça'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _registros.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.checkroom_outlined,
                                  size: 48,
                                  color: cores.primary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Nenhuma peça cadastrada',
                                  textAlign: TextAlign.center,
                                  style: tema.textTheme.titleMedium,
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: _registros.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, indice) {
                              final registro = _registros[indice];

                              return Card.outlined(
                                margin: EdgeInsets.zero,
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  leading: Icon(
                                    Icons.checkroom_outlined,
                                    color: cores.primary,
                                  ),
                                  title: Text(registro.peca),
                                  subtitle: Text(
                                    'Tecido: ${registro.tecido}\n'
                                    'Cliente: ${registro.cliente}',
                                  ),
                                  isThreeLine: true,
                                  onTap: () => _abrirFormulario(registro),
                                  trailing: IconButton(
                                    tooltip: 'Excluir peça',
                                    onPressed: () => _excluirPeca(registro),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: cores.error,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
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
