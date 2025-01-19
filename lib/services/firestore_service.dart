import 'package:cloud_firestore/cloud_firestore.dart';



class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument(String collection, String docId) async {
    return await _firestore.collection(collection).doc(docId).get();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> getDocumentFromName(String collection, String where) async {
    return await _firestore.collection(collection).where('name', isEqualTo: where).get();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessageSubcollecionWhere(String collection, String subcollection, String id, String where) {
    return _firestore.collection(collection).doc(id).collection(subcollection).where(where, isEqualTo: false).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessageSubcollecionOrdered(String collection, String subcollection, String id, String order) {
    return _firestore.collection(collection).doc(id).collection(subcollection).orderBy(order, descending: true).snapshots();
  }

  Future<void> updateMessage(String collection, String docId, String subcollection, String subDocId, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(docId).collection(subcollection).doc(subDocId).update(data);
  }

  Future<void> setDocument(String collection, String docId, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(docId).set(data);
  }

  Future<void> updateDocument(String collection, String docId, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(docId).update(data);
  }

  Future<void> deleteDocument(String collection, String docId) async {
    await _firestore.collection(collection).doc(docId).delete();
  }
}
