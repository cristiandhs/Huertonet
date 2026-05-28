import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/parcela_model.dart';

class ZonasServices {
  static const String _collectionName = 'zonas';
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection(_collectionName);

  Stream<List<ParcelaModel>> watchAll() {
    return _collection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return ParcelaModel.fromJson(data);
      }).toList();
    });
  }

  Future<void> setResponsable({
    required String zonaId,
    String? responsableId,
    String? responsableNombre,
  }) async {
    await _collection.doc(zonaId).set(
      {
        'responsableId': responsableId,
        'responsableNombre': responsableNombre,
      },
      SetOptions(merge: true),
    );
  }

  Future<List<ParcelaModel>> getAll() async {
    final snapshot = await _collection.get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return ParcelaModel.fromJson(data);
    }).toList();
  }

  Future<ParcelaModel?> getById(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    data['id'] = doc.id;
    return ParcelaModel.fromJson(data);
  }

  Future<ParcelaModel> add(ParcelaModel zona) async {
    final docRef = zona.id.isEmpty ? _collection.doc() : _collection.doc(zona.id);
    final newItem = zona.copyWith(id: docRef.id);
    await docRef.set(newItem.toJson());
    return newItem;
  }

  Future<bool> update(ParcelaModel zona) async {
    if (zona.id.isEmpty) return false;
    await _collection.doc(zona.id).set(
          zona.toJson(),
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
