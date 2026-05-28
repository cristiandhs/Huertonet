import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/participante_model.dart';

class ParticipantesServices {
  static const String _collectionName = 'participantes';
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection(_collectionName);

  Stream<List<ParticipanteModel>> watchAll() {
    return _collection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return ParticipanteModel.fromJson(data);
      }).toList();
    });
  }

  Future<List<ParticipanteModel>> getAll() async {
    final snapshot = await _collection.get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ParticipanteModel.fromJson(data);
    }).toList();
  }

  Future<ParticipanteModel?> getById(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    data['id'] = doc.id;
    return ParticipanteModel.fromJson(data);
  }

  Future<ParticipanteModel> add(ParticipanteModel participante) async {
    final docRef = participante.id.isEmpty
        ? _collection.doc()
        : _collection.doc(participante.id);
    final newItem = participante.copyWith(id: docRef.id);
    await docRef.set(newItem.toJson());
    return newItem;
  }

  Future<bool> update(ParticipanteModel participante) async {
    if (participante.id.isEmpty) return false;
    await _collection.doc(participante.id).set(
          participante.toJson(),
          SetOptions(merge: true),
        );
    return true;
  }

  Future<bool> delete(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return false;
    await _collection.doc(id).delete();
    return true;
  }
}
