class ParticipanteModel {
  final String id;
  final String nombreCompleto;
  final String correo;
  final String zonaDisponible;
  final String experiencia;
  final List<String> diasDisponibles;

  ParticipanteModel({
    required this.id,
    required this.nombreCompleto,
    required this.correo,
    required this.zonaDisponible,
    required this.experiencia,
    required this.diasDisponibles,
  });

  ParticipanteModel copyWith({
    String? id,
    String? nombreCompleto,
    String? correo,
    String? zonaDisponible,
    String? experiencia,
    List<String>? diasDisponibles,
  }) {
    return ParticipanteModel(
      id: id ?? this.id,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      correo: correo ?? this.correo,
      zonaDisponible: zonaDisponible ?? this.zonaDisponible,
      experiencia: experiencia ?? this.experiencia,
      diasDisponibles: diasDisponibles ?? this.diasDisponibles,
    );
  }

  factory ParticipanteModel.fromJson(Map<String, dynamic> json) {
    return ParticipanteModel(
      id: json['id'] as String,
      nombreCompleto: json['nombreCompleto'] as String,
      correo: json['correo'] as String,
      zonaDisponible: json['zonaDisponible'] as String,
      experiencia: json['experiencia'] as String,
      diasDisponibles:
          (json['diasDisponibles'] as List<dynamic>).cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombreCompleto': nombreCompleto,
      'correo': correo,
      'zonaDisponible': zonaDisponible,
      'experiencia': experiencia,
      'diasDisponibles': diasDisponibles,
    };
  }
}
