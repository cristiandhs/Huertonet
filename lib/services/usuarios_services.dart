import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UsuariosServices {
  static const String _collectionName = 'usuarios';
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection(_collectionName);

  Stream<List<UserModel>> watchAll() {
    return _collection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return UserModel.fromJson(data);
      }).toList();
    });
  }

  Future<List<UserModel>> getAll() async {
    final snapshot = await _collection.get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return UserModel.fromJson(data);
    }).toList();
  }

  Future<UserModel?> getById(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    data['id'] = doc.id;
    return UserModel.fromJson(data);
  }

  Future<UserModel> add(UserModel user) async {
    final docRef = user.id.isEmpty ? _collection.doc() : _collection.doc(user.id);
    final newItem = user.copyWith(id: docRef.id);
    await docRef.set(newItem.toJson());
    return newItem;
  }

  Future<bool> update(UserModel user) async {
    if (user.id.isEmpty) return false;
    await _collection.doc(user.id).set(
          user.toJson(),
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
