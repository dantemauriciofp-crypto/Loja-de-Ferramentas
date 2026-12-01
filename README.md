# Clínica Veterinária

**Tecnologia de Construção de Software I (CMP2304)** · **P4, Prova Individual 08** · PUC Goiás

Aplicativo Flutter que lista, cadastra, edita e exclui consultas pela API REST fornecida para a avaliação. Cada consulta tem Tutor, Pet e Valor. O formulário valida os três campos e aceita valor decimal com vírgula ou ponto. A edição preserva o ID retornado pela API e a exclusão pede confirmação.

## Executar no Android Studio

1. Instale o Flutter SDK e configure o Android Studio com o plugin Flutter, o SDK Android e um emulador. A estrutura do projeto foi gerada com o Flutter 3.50.1. [Configuração oficial do ambiente Android](https://docs.flutter.dev/platform-integration/android/setup)
2. Em **File → Open**, abra a pasta do projeto que contém `pubspec.yaml`.
3. Execute a API fornecida pelo professor na porta `3000`. No navegador do computador, `http://localhost:3000/consultas` deve mostrar uma lista JSON.
4. Em **Tools → Device Manager**, inicie um emulador. No terminal aberto na pasta do projeto, execute os comandos abaixo.

   ```powershell
   flutter pub get
   flutter run
   ```

   No Android Studio, o botão **Run** executa o mesmo ponto de entrada em `lib/main.dart`.

## Endereço da API

| Ambiente | URL de consultas |
| --- | --- |
| Emulador Android | `http://10.0.2.2:3000/consultas` |
| Simulador iOS no Mac com a API em execução | `http://localhost:3000/consultas` |

Em um dispositivo físico, use o IP do computador onde a API está rodando. Conecte o computador e o dispositivo à mesma rede e execute `flutter run` com a URL completa. No iOS, autorize o acesso à rede local quando solicitado.

```powershell
flutter run --dart-define=CONSULTAS_API_URL=http://192.168.1.10:3000/consultas
```

Troque `192.168.1.10` pelo IP do computador. No emulador Android, `10.0.2.2` aponta para o computador que hospeda o emulador. [Rede do emulador Android](https://developer.android.com/studio/run/emulator-networking-address?hl=pt-br)

## Contrato REST

| Método | Rota | Operação |
| --- | --- | --- |
| `GET` | `/consultas` | Listar consultas |
| `POST` | `/consultas` | Cadastrar uma consulta |
| `PUT` | `/consultas/:id` | Editar a consulta selecionada |
| `DELETE` | `/consultas/:id` | Excluir a consulta selecionada |

O `POST` e o `PUT` enviam os dados no formato abaixo. O ID vem da API.

```json
{"tutor":"Ana","pet":"Mel","valor":12.5}
```

## Conferir o fluxo

1. Em **Nova consulta**, preencha Tutor, Pet e Valor. Salve e confira a consulta na lista.
2. Selecione a consulta, altere o valor e salve. Confira a atualização do mesmo registro.
3. Tente salvar com um campo vazio, com apenas espaços ou com um valor inválido. O formulário deve indicar a correção.
4. Toque na lixeira. Teste **Cancelar** e depois confirme a exclusão.

`flutter test` verifica o fluxo com respostas simuladas da API. [Guia de requisições HTTP em Flutter](https://docs.flutter.dev/cookbook/networking)
