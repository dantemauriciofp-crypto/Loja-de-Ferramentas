class Consulta {
  const Consulta({
    required this.id,
    required this.tutor,
    required this.pet,
    required this.valor,
  });

  final String id;
  final String tutor;
  final String pet;
  final double valor;

  factory Consulta.fromJson(Object? json) {
    if (json case {
      'id': final Object id,
      'tutor': final String tutor,
      'pet': final String pet,
      'valor': final num valor,
    } when (id is int || id is String && id.isNotEmpty) && valor.isFinite) {
      return Consulta(
        id: id.toString(),
        tutor: tutor,
        pet: pet,
        valor: valor.toDouble(),
      );
    }
    throw const FormatException('Registro de consulta inválido.');
  }
}
