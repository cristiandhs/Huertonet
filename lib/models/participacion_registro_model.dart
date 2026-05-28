import 'package:cloud_firestore/cloud_firestore.dart';

class ParticipacionRegistroModel {
  final String id;
  final String participanteNombre;
  final String? participanteId;
  final String zonaId;
  final String zonaNombre;
  final double horas;
  final List<String> tareas;
  final DateTime fecha;

  ParticipacionRegistroModel({
    required this.id,
    required this.participanteNombre,
    required this.zonaId,
    required this.zonaNombre,
    required this.horas,
    required this.tareas,
    required this.fecha,
    this.participanteId,
  });

  factory ParticipacionRegistroModel.fromJson(Map<String, dynamic> json) {
    final rawFecha = json['fecha'];
    final fecha = rawFecha is Timestamp ? rawFecha.toDate() : rawFecha as DateTime;
    return ParticipacionRegistroModel(
      id: json['id'] as String,
      participanteNombre: json['participanteNombre'] as String,
      participanteId: json['participanteId'] as String?,
      zonaId: json['zonaId'] as String,
      zonaNombre: json['zonaNombre'] as String,
      horas: (json['horas'] as num).toDouble(),
      tareas: (json['tareas'] as List<dynamic>).cast<String>(),
      fecha: fecha,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participanteNombre': participanteNombre,
      'participanteId': participanteId,
      'zonaId': zonaId,
      'zonaNombre': zonaNombre,
      'horas': horas,
      'tareas': tareas,
      'fecha': fecha,
    };
  }
}
