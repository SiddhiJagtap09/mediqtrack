import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final _db = FirebaseFirestore.instance;

  static Future saveLog({
    required String medicineId,
    required String action,
  }) async {
    await _db.collection("medicine_logs").add({
      "medicineId": medicineId,
      "action": action,
      "time": DateTime.now(),
    });
  }
}
