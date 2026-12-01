class Consulta {
  const Consulta({
    this.id,
    required this.tutor,
    required this.pet,
    required this.valor,
  });

  // A API pode gerar identificadores numéricos ou textuais.
  final Object? id;
  final String tutor;
  final String pet;
  final double valor;

  factory Consulta.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final tutor = json['tutor'];
    final pet = json['pet'];
    final valor = json['valor'];
    if ((id is! int && id is! String) ||
        id.toString().trim().isEmpty ||
        tutor is! String ||
        pet is! String ||
        valor is! num ||
        !valor.isFinite) {
      throw const FormatException('Consulta fora do contrato da API.');
    }
    return Consulta(id: id, tutor: tutor, pet: pet, valor: valor.toDouble());
  }

  // O id é gerado pelo servidor e usado na URL de edição/exclusão.
  Map<String, dynamic> toJson() => {'tutor': tutor, 'pet': pet, 'valor': valor};

  String get valorFormatado =>
      'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
}
