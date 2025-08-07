import 'dart:typed_data';

class Persona {
  final int? id;
  final String? nombre;
  final int? edadEstimada;
  final String? nacionalidad;
  final DateTime fechaHoraDetencion;
  final double? latitud;
  final double? longitud;
  final String descripcion;
  final Uint8List? foto;
  final String? notaVoz;

  Persona({
    this.id,
    this.nombre,
    this.edadEstimada,
    this.nacionalidad,
    required this.fechaHoraDetencion,
    this.latitud,
    this.longitud,
    required this.descripcion,
    this.foto,
    this.notaVoz,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'edadEstimada': edadEstimada,
      'nacionalidad': nacionalidad,
      'fechaHoraDetencion': fechaHoraDetencion.toIso8601String(),
      'latitud': latitud,
      'longitud': longitud,
      'descripcion': descripcion,
      'foto': foto,
      'notaVoz': notaVoz,
    };
  }

  factory Persona.fromMap(Map<String, dynamic> map) {
    return Persona(
      id: map['id'],
      nombre: map['nombre'],
      edadEstimada: map['edadEstimada'],
      nacionalidad: map['nacionalidad'],
      fechaHoraDetencion: DateTime.parse(map['fechaHoraDetencion']),
      latitud: map['latitud'],
      longitud: map['longitud'],
      descripcion: map['descripcion'],
      foto: map['foto'],
      notaVoz: map['notaVoz'],
    );
  }
}