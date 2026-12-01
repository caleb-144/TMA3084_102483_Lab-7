
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>>
      get _services {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('User is not logged in.');
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('services');
  }

  // CREATE
  Future<void> addService({
    required String name,
    required String category,
    required String location,
    required String description,
    required String status,
  }) async {
    await _services.add({
      'name': name,
      'category': category,
      'location': location,
      'description': description,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // READ
  Stream<QuerySnapshot<Map<String, dynamic>>>
      getServices() {
    return _services
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // UPDATE
  Future<void> updateService({
    required String id,
    required String name,
    required String category,
    required String location,
    required String description,
    required String status,
  }) async {
    await _services.doc(id).update({
      'name': name,
      'category': category,
      'location': location,
      'description': description,
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE
  Future<void> deleteService(String id) async {
    await _services.doc(id).delete();
  }
}
