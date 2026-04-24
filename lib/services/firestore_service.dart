import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> setDocument({
    required String path,
    required Map<String, dynamic> data,
    bool merge = true,
  }) {
    return _firestore.doc(path).set(data, SetOptions(merge: merge));
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument(String path) {
    return _firestore.doc(path).get();
  }

  Future<void> addDocument({
    required String collectionPath,
    required String documentId,
    required Map<String, dynamic> data,
  }) {
    return _firestore
        .collection(collectionPath)
        .doc(documentId)
        .set(data)
        .timeout(const Duration(seconds: 12));
  }
}
