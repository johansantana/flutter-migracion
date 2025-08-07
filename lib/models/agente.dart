class Agente {
  final String? foto;
  final String nombre;
  final String apellido;
  final String matricula;
  final String fraseMotivadora;

  Agente({
    this.foto,
    required this.nombre,
    required this.apellido,
    required this.matricula,
    required this.fraseMotivadora,
  });

  String get nombreCompleto => '$nombre $apellido';

  Map<String, dynamic> toMap() {
    return {
      'foto': foto,
      'nombre': nombre,
      'apellido': apellido,
      'matricula': matricula,
      'fraseMotivadora': fraseMotivadora,
    };
  }

  factory Agente.fromMap(Map<String, dynamic> map) {
    return Agente(
      foto: map['foto'],
      nombre: map['nombre'],
      apellido: map['apellido'],
      matricula: map['matricula'],
      fraseMotivadora: map['fraseMotivadora'],
    );
  }
}