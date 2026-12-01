# Enunciado original — Prova individual 08

Fonte: página 8 de `Tec Const Soft P4 Turma SEG-QUI.pdf`, fornecido para a avaliação.

```text
PONTIFÍCIA UNIVERSIDADE CATÓLICA DE GOIÁS 
Escola Politécnica e de Artes  
 
CMP2304 | P4 | Flutter + API REST 
CMP2304 - TECNOLOGIA DE CONSTRUÇÃO DE SOFTWARE I - Prova P4 
PROVA INDIVIDUAL 08  |  Tema: Clínica Veterinária 
Turma: ____________________     Aluno(a): __________________________________________ 
Tempo máximo: 30 minutos     |     Valor: 10,0 pontos     |     Modalidade: prática 
Questão única: aplicativo Flutter consumindo API REST (10,0 pontos) 
Desenvolva um aplicativo Flutter para gerenciar consultas no contexto de Clínica Veterinária. A aplicação deverá consumir uma 
API REST já disponível e executar as quatro operações CRUD (listar, cadastrar, alterar e excluir) sobre o recurso “consulta”. 
Campos obrigatórios: Tutor (tutor: String), Pet (pet: String) e Valor (valor: double). O identificador id é gerado pela API e deve ser 
preservado nas alterações e exclusões. 
Contrato REST fornecido para a avaliação 
URL-base: http://10.0.2.2:3000/consultas (emulador Android). Em iOS, utilizar http://localhost:3000/consultas, desde que a API 
esteja no mesmo computador. Ajustar IP quando usar dispositivo físico. 
GET /consultas → lista JSON; POST /consultas → cadastra; PUT /consultas/:id → atualiza; DELETE /consultas/:id → remove. Corpo 
de POST e PUT: {"tutor": "...", "pet": "...", "valor": 12.5}. Cada item retornado possui id e os três campos. 
Requisitos funcionais 
• Exibir os registros retornados pelo GET em uma lista com os três campos. 
• Cadastrar novo registro usando formulário com três entradas e POST. 
• Editar registro existente, preenchendo previamente o formulário e enviando PUT. 
• Excluir registro selecionado via DELETE, com confirmação antes de apagar. 
• Atualizar a listagem após cadastrar, editar ou excluir; informar erro quando a API falhar. 
Critérios de avaliação (10,0 pontos) 
GET/listagem: 2,0 | POST/cadastro: 2,0 | PUT/edição: 2,0 | DELETE/exclusão: 2,0 | Integração, validação e atualização da 
interface: 1,0 | Organização e entrega do repositório: 1,0. 
Instruções obrigatórias de entrega 
A prova deverá ser entregue via link pelo Microsoft Teams referente a disciplina que você está cursando atualmente, no 
formulário de entrega digite o seu nome completo. Copie o enunciado da questão e cole o link público do github para que o 
professor saiba o contexto de qual questão deverá ser avaliada. Escreva seu nome legível para facilitar a identificação na prova. 
Entregue o link de um repositório GitHub PÚBLICO contendo todos os arquivos-fonte Flutter necessários, pubspec.yaml e 
um README com instruções de execução e URL-base utilizada. Não entregue apenas capturas de tela ou trechos isolados 
de código. 
Premissa da prova: API e banco já preparados pelo professor. Não é necessário desenvolver Node.js, SQL ou servidor nesta 
avaliação.
```
