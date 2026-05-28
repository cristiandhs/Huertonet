import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/participacion_registro_model.dart';

class ParticipacionesServices {
  static const String _collectionName = 'participaciones';
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection(_collectionName);

  Stream<List<ParticipacionRegistroModel>> watchAll() {
    return _collection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return ParticipacionRegistroModel.fromJson(data);
      }).toList();
    });
  }

  Stream<List<ParticipacionRegistroModel>> watchByParticipante(String nombre) {
    return _collection
        .where('participanteNombre', isEqualTo: nombre)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return ParticipacionRegistroModel.fromJson(data);
      }).toList();
    });
  }

  Future<void> add(ParticipacionRegistroModel registro) async {
    final docRef = registro.id.isEmpty ? _collection.doc() : _collection.doc(registro.id);
    final newItem = ParticipacionRegistroModel(
      id: docRef.id,
      participanteNombre: registro.participanteNombre,
      participanteId: registro.participanteId,
      zonaId: registro.zonaId,
      zonaNombre: registro.zonaNombre,
      horas: registro.horas,
      tareas: registro.tareas,
      fecha: registro.fecha,
    );
    await docRef.set(newItem.toJson());
  }
}
