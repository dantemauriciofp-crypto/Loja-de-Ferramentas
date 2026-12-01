# Ateliê de Costura

Aplicativo Flutter da AED 28 de Tecnologia de Construção de Software I (CMP2304). Cada registro tem três campos obrigatórios, **Peça**, **Tecido** e **Cliente**.

## Executar

Projeto configurado com Flutter 3.50 e Dart 3.14.

Abra a pasta `atelie_de_costura` no Android Studio, selecione um emulador ou dispositivo Android e clique em **Run**. Para executar pelo terminal no Chrome, entre na pasta que contém o `pubspec.yaml` e use os comandos abaixo.

```bash
flutter pub get
flutter run -d chrome
```

## Testar o aplicativo

1. Clique em **Nova peça**. Tente salvar com campos vazios ou preenchidos apenas com espaços.
2. Preencha **Peça** com `Saia`, **Tecido** com `Linho` e **Cliente** com `Sara`. Clique em **Salvar** e confira os três dados na lista.
3. Toque em **Saia**, altere a peça para `Saia midi` e salve. O mesmo registro aparece com o novo título.
4. Toque na lixeira do registro e confirme a exclusão. A peça sai da lista na hora.

## Como funciona

`ListaPecas` mantém os registros em uma lista em memória. `FormularioPeca` usa `Form` para validar os campos e `trim()` para remover espaços das extremidades. `Navigator` retorna o registro ao salvar. A tela de listagem usa `setState` para atualizar a interface após cada operação. A lista começa vazia sempre que o aplicativo é iniciado.

## Verificações automatizadas

```bash
flutter analyze
flutter test
```

## Referências

- [Flutter — validação de formulário](https://docs.flutter.dev/cookbook/forms/validation)
- [Flutter — retornar dados de outra tela](https://docs.flutter.dev/cookbook/navigation/returning-data)
- [Flutter — método setState](https://api.flutter.dev/flutter/widgets/State/setState.html)
