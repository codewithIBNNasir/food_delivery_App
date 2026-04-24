import 'package:firebase_database/firebase_database.dart';

class RealtimeDatabaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  Future<void> setDocument({
    required String path,
    required Map<String, dynamic> data,
  }) {
    return _database.ref(path).set(data).timeout(const Duration(seconds: 12));
  }

  Future<DataSnapshot> getDocument(String path) {
    return _database.ref(path).get().timeout(const Duration(seconds: 12));
  }
}
