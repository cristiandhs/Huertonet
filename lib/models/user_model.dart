class UserModel {
  final String id;
  final String nombreCompleto;
  final String correo;
  final String telefono;
  final String zona;

  UserModel({
    required this.id,
    required this.nombreCompleto,
    required this.correo,
    required this.telefono,
    required this.zona,
  });

  UserModel copyWith({
    String? id,
    String? nombreCompleto,
    String? correo,
    String? telefono,
    String? zona,
  }) {
    return UserModel(
      id: id ?? this.id,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      correo: correo ?? this.correo,
      telefono: telefono ?? this.telefono,
      zona: zona ?? this.zona,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      nombreCompleto: json['nombreCompleto'] as String,
      correo: json['correo'] as String,
      telefono: json['telefono'] as String,
      zona: json['zona'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombreCompleto': nombreCompleto,
      'correo': correo,
      'telefono': telefono,
      'zona': zona,
    };
  }
}
