class ParcelaModel {
  final String id;
  final String nombre;
  final String tamano;
  final String categoria;
  final String cultivos;
  final String estado;
  final String? responsableId;
  final String? responsableNombre;

  ParcelaModel({
    required this.id,
    required this.nombre,
    required this.tamano,
    required this.categoria,
    required this.cultivos,
    required this.estado,
    this.responsableId,
    this.responsableNombre,
  });

  ParcelaModel copyWith({
    String? id,
    String? nombre,
    String? tamano,
    String? categoria,
    String? cultivos,
    String? estado,
    String? responsableId,
    String? responsableNombre,
  }) {
    return ParcelaModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      tamano: tamano ?? this.tamano,
      categoria: categoria ?? this.categoria,
      cultivos: cultivos ?? this.cultivos,
      estado: estado ?? this.estado,
      responsableId: responsableId ?? this.responsableId,
      responsableNombre: responsableNombre ?? this.responsableNombre,
    );
  }

  factory ParcelaModel.fromJson(Map<String, dynamic> json) {
    return ParcelaModel(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      tamano: json['tamano'] as String,
      categoria: json['categoria'] as String,
      cultivos: json['cultivos'] as String,
      estado: json['estado'] as String,
      responsableId: json['responsableId'] as String?,
      responsableNombre: json['responsableNombre'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'tamano': tamano,
      'categoria': categoria,
      'cultivos': cultivos,
      'estado': estado,
      'responsableId': responsableId,
      'responsableNombre': responsableNombre,
    };
  }
}
