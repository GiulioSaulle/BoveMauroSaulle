import 'package:cloud_firestore/cloud_firestore.dart';

abstract class FirestoreService {
  Future<DocumentSnapshot<Map<String, dynamic>>>  getDocument(String collection, String docId);
  Future<void> setDocument(String collection, String docId, Map<String, dynamic> data);
}

class FirebaseFirestoreService implements FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument(String collection, String docId) async {
    return await _firestore.collection(collection).doc(docId).get();
  }

  @override
  Future<void> setDocument(String collection, String docId, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(docId).set(data);
  }
}
