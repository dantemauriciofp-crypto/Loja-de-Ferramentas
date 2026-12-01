# Clínica Veterinária — P4, prova individual 08

**Aluno:** Dante Mauricio Fernandes de Paula  
**Disciplina:** CMP2304 — Tecnologia de Construção de Software I — PUC Goiás  
**Tema:** consultas veterinárias com Flutter e API REST.

O aplicativo lista, cadastra, edita e exclui consultas usando a API fornecida pelo professor. Cada consulta contém **tutor**, **pet** e **valor**. O identificador **id** é recebido do servidor e preservado na URL das alterações e exclusões.

O [enunciado completo da versão 08](docs/enunciado-prova-08.md) está incluído neste projeto.

## Baixar o projeto

A P4 está na branch `prova-p4-clinica-veterinaria`. Para baixar exatamente esta versão:

```powershell
git clone --branch prova-p4-clinica-veterinaria --single-branch https://github.com/dantemauriciofp-crypto/Loja-de-Ferramentas.git clinica_veterinaria_p4
cd clinica_veterinaria_p4
```

Também é possível usar **Code → Download ZIP** enquanto esta branch estiver selecionada no GitHub.

## Executar no Android Studio / Windows

1. Use o Flutter **3.50.1**, versão usada na configuração Android deste projeto, e o Android Studio com os plugins Flutter e Dart. Instale os componentes Android indicados por `flutter doctor`.
2. Em **File → Open**, abra a pasta que contém `pubspec.yaml`.
3. No terminal dessa pasta, execute:

   ```powershell
   flutter doctor
   flutter pub get
   ```

4. Em **Tools → Device Manager**, inicie o emulador Android.
5. Confirme com o professor que a API está em execução na porta **3000**. A URL padrão do aplicativo é **http://10.0.2.2:3000/consultas**, conforme o enunciado.
6. Selecione o emulador no Android Studio e clique em **Run ▶**, ou execute:

   ```powershell
   flutter run
   ```

O ponto de entrada é `lib/main.dart`. A permissão de internet e o acesso HTTP local já estão configurados no Android.

## Endereço da API

`API_BASE_URL` representa a URL **completa do recurso**, incluindo `/consultas`.

| Ambiente | URL-base |
| --- | --- |
| Emulador Android, API no mesmo computador | `http://10.0.2.2:3000/consultas` (padrão) |
| Simulador iOS, API no mesmo Mac | `http://localhost:3000/consultas` |
| Chrome, API no mesmo computador | `http://localhost:3000/consultas` |
| Celular físico | `http://IP_DO_COMPUTADOR:3000/consultas` |

Para outro endereço, passe a URL ao executar. Exemplo para um celular físico com a API em `192.168.1.10`:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/consultas
```

O celular e o computador precisam estar na mesma rede, e a API deve aceitar conexões pela rede e pelo firewall. Substitua o IP do exemplo pelo endereço real informado para o servidor.

Para executar no Chrome:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/consultas
```

No navegador, a API precisa permitir CORS para a origem do aplicativo. O emulador Android é o ambiente indicado no enunciado e não depende da configuração CORS do navegador.

No simulador iOS, em um Mac com Xcode configurado, selecione o simulador e execute `flutter run --dart-define=API_BASE_URL=http://localhost:3000/consultas`. Os arquivos iOS estão incluídos, com acesso à rede local configurado.

## Contrato REST

| Operação | Método e caminho | Comportamento |
| --- | --- | --- |
| Listar | `GET /consultas` | Retorna uma lista JSON com `id`, `tutor`, `pet` e `valor` |
| Cadastrar | `POST /consultas` | Envia os três campos; a API gera o `id` |
| Editar | `PUT /consultas/:id` | Usa o `id` original na URL e envia os três campos |
| Excluir | `DELETE /consultas/:id` | Usa o `id` original após confirmação |

Corpo de POST e PUT:

```json
{"tutor": "João", "pet": "Mel", "valor": 120.5}
```

Exemplo de resposta do GET:

```json
[{"id": 1, "tutor": "João", "pet": "Mel", "valor": 120.5}]
```

O aplicativo aceita identificadores numéricos ou textuais, respostas de sucesso HTTP 2xx e exclusão com resposta vazia (204).

## Uso e validação

1. A tela inicial faz um GET e mostra tutor, pet e valor de cada consulta.
2. **Nova consulta** abre o formulário com três campos obrigatórios. Valor aceita vírgula ou ponto decimal, como `120,50` ou `120.50`, sem separador de milhar, com até duas casas decimais e valor maior ou igual a zero.
3. O botão de lápis abre o mesmo formulário com os dados já preenchidos e envia PUT ao salvar.
4. A lixeira solicita confirmação antes do DELETE. Cancelar mantém a consulta.
5. Cada operação bem-sucedida é seguida por um novo GET. O botão de atualizar e o gesto de puxar a lista também recarregam os dados.
6. Falhas HTTP, conexão indisponível, tempo de resposta excedido ou JSON inválido geram mensagens. Uma falha ao salvar mantém o formulário preenchido. Se uma operação funcionar e o GET seguinte falhar, o aplicativo informa que a operação foi concluída e que a lista precisa ser atualizada.

**A API e o banco são fornecidos pelo professor, conforme a premissa da prova.** Não há servidor Node.js ou banco local neste projeto. Para uso real, o servidor precisa estar disponível; os testes automatizados usam respostas simuladas.

## Organização

| Arquivo | Responsabilidade |
| --- | --- |
| `lib/main.dart` | Inicialização e tema |
| `lib/models/consulta.dart` | Modelo, JSON e apresentação do valor |
| `lib/services/consulta_api.dart` | Requisições REST e tratamento de erros |
| `lib/screens/consultas_page.dart` | Listagem, atualização e confirmação de exclusão |
| `lib/screens/consulta_form_page.dart` | Cadastro, edição e validação |
| `test/` | Verificação do contrato REST e dos fluxos da interface |
| `docs/enunciado-prova-08.md` | Enunciado da versão correta |

## Verificação

```powershell
flutter analyze
flutter test
```

Os testes cobrem o CRUD completo com atualização por GET, preservação de identificadores, formato JSON, vírgula decimal, validação, cancelamento da exclusão, falhas da API e tentativa posterior de recuperação. Eles não comprovam disponibilidade da API do professor.

**Verificação em 01/12/2026:** Flutter 3.50.1 e Dart 3.14.0; `flutter analyze` sem problemas e **16 testes aprovados** em `flutter test`, com respostas HTTP simuladas. A conexão com o servidor do professor deve ser conferida no ambiente da avaliação.

## Entrega no Teams

No formulário, informe **Dante Mauricio Fernandes de Paula**, copie o enunciado da **prova individual 08 — Clínica Veterinária** e cole o link desta branch:

https://github.com/dantemauriciofp-crypto/Loja-de-Ferramentas/tree/prova-p4-clinica-veterinaria

## Referências oficiais

- [Flutter: instalação](https://docs.flutter.dev/install/manual).
- [Flutter: configuração Android](https://docs.flutter.dev/platform-integration/android/setup).
- [Flutter: buscar dados via HTTP](https://docs.flutter.dev/cookbook/networking/fetch-data).
- [Flutter: enviar dados](https://docs.flutter.dev/cookbook/networking/send-data).
- [Flutter: atualizar dados](https://docs.flutter.dev/cookbook/networking/update-data).
- [Flutter: excluir dados](https://docs.flutter.dev/cookbook/networking/delete-data).
- [Flutter: formulário com validação](https://docs.flutter.dev/cookbook/forms/validation).
- [Flutter: conexões HTTP locais](https://docs.flutter.dev/release/breaking-changes/network-policy-ios-android).
- Enunciado fornecido: `Tec Const Soft P4 Turma SEG-QUI.pdf`, página 8.
