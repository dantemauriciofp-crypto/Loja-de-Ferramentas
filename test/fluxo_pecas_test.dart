import 'package:atelie_de_costura/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Valida os três campos e lista a peça cadastrada', (
    tester,
  ) async {
    await tester.pumpWidget(const AtelieApp());
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma peça cadastrada'), findsOneWidget);

    await tester.tap(find.text('Nova peça'));
    await tester.pumpAndSettle();
    await _salvar(tester);
    expect(find.text('Preencha este campo.'), findsNWidgets(3));

    await _preencher(tester, peca: '   ', tecido: '  ', cliente: '\u00a0');
    await _salvar(tester);
    expect(find.text('Preencha este campo.'), findsNWidgets(3));

    await _preencher(
      tester,
      peca: '  Saia  ',
      tecido: ' Linho ',
      cliente: ' Sara ',
    );
    await _salvar(tester);

    expect(find.text('Saia'), findsOneWidget);
    expect(find.text('Tecido: Linho\nCliente: Sara'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);
  });

  testWidgets('Edita a peça selecionada e exclui somente após confirmar', (
    tester,
  ) async {
    await tester.pumpWidget(const AtelieApp());
    await tester.pumpAndSettle();
    await _cadastrar(tester, peca: 'Saia', tecido: 'Linho', cliente: 'Sara');
    await _cadastrar(tester, peca: 'Blusa', tecido: 'Algodão', cliente: 'Ana');

    await tester.tap(find.text('Saia'));
    await tester.pumpAndSettle();
    expect(find.text('Editar peça'), findsOneWidget);
    final campos = tester.widgetList<EditableText>(find.byType(EditableText));
    expect(campos.map((campo) => campo.controller.text), [
      'Saia',
      'Linho',
      'Sara',
    ]);

    await _preencher(
      tester,
      peca: 'Saia midi',
      tecido: 'Seda',
      cliente: 'Sara',
    );
    await _salvar(tester);
    expect(find.text('Saia'), findsNothing);
    expect(find.text('Saia midi'), findsOneWidget);
    expect(find.text('Tecido: Seda\nCliente: Sara'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(2));

    final excluirSaia = find.descendant(
      of: find.widgetWithText(ListTile, 'Saia midi'),
      matching: find.byTooltip('Excluir peça'),
    );
    await tester.tap(excluirSaia);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Saia midi'), findsOneWidget);

    await tester.tap(excluirSaia);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Saia midi'), findsNothing);
    expect(find.text('Blusa'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);
  });
}

Future<void> _preencher(
  WidgetTester tester, {
  required String peca,
  required String tecido,
  required String cliente,
}) async {
  final campos = find.byType(TextFormField);
  await tester.enterText(campos.at(0), peca);
  await tester.enterText(campos.at(1), tecido);
  await tester.enterText(campos.at(2), cliente);
}

Future<void> _salvar(WidgetTester tester) async {
  await tester.tap(find.text('Salvar'));
  await tester.pumpAndSettle();
}

Future<void> _cadastrar(
  WidgetTester tester, {
  required String peca,
  required String tecido,
  required String cliente,
}) async {
  await tester.tap(find.text('Nova peça'));
  await tester.pumpAndSettle();
  await _preencher(tester, peca: peca, tecido: tecido, cliente: cliente);
  await _salvar(tester);
}
