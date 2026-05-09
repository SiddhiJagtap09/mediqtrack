// FILE: lib/services/token_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class TokenService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// =====================================================
  /// DOC ID
  /// =====================================================

  static String tokenDocId({
    required String hospitalName,
    required String doctorName,
  }) {
    return "${hospitalName}_${doctorName}"
        .replaceAll(" ", "_")
        .replaceAll(".", "");
  }

  /// =====================================================
  /// GENERATE NEXT TOKEN
  /// =====================================================

  static Future<int> generateNextToken({
    required String hospitalName,
    required String doctorName,
  }) async {
    final ref = firestore.collection("hospital_tokens").doc(
          tokenDocId(
            hospitalName: hospitalName,
            doctorName: doctorName,
          ),
        );

    return firestore.runTransaction<int>(
      (transaction) async {
        final snapshot = await transaction.get(ref);

        int lastToken = 1;

        int currentRunning = 0;

        if (snapshot.exists) {
          final data = snapshot.data();

          lastToken = data?["lastTokenNumber"] ?? 1;

          currentRunning = data?["currentRunningToken"] ?? 0;
        }

        /// START TOKENS FROM A-2
        int nextToken = lastToken + 1;

        if (nextToken < 2) {
          nextToken = 2;
        }

        transaction.set(
          ref,
          {
            "hospitalName": hospitalName,
            "doctorName": doctorName,
            "lastTokenNumber": nextToken,
            "currentRunningToken": currentRunning,
            "updatedAt": Timestamp.now(),
          },
          SetOptions(
            merge: true,
          ),
        );

        return nextToken;
      },
    );
  }

  /// =====================================================
  /// GET CURRENT RUNNING TOKEN
  /// =====================================================

  static Future<int> getCurrentRunningToken({
    required String hospitalName,
    required String doctorName,
  }) async {
    try {
      final doc = await firestore
          .collection(
            "hospital_tokens",
          )
          .doc(
            tokenDocId(
              hospitalName: hospitalName,
              doctorName: doctorName,
            ),
          )
          .get();

      if (!doc.exists) {
        return 0;
      }

      final data = doc.data();

      return data?["currentRunningToken"] ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// =====================================================
  /// UPDATE CURRENT TOKEN
  /// =====================================================

  static Future<void> updateCurrentRunningToken({
    required String hospitalName,
    required String doctorName,
    required int tokenNumber,
  }) async {
    await firestore
        .collection("hospital_tokens")
        .doc(
          tokenDocId(
            hospitalName: hospitalName,
            doctorName: doctorName,
          ),
        )
        .set({
      "hospitalName": hospitalName,
      "doctorName": doctorName,
      "currentRunningToken": tokenNumber,
      "updatedAt": Timestamp.now(),
    }, SetOptions(merge: true));
  }

  /// =====================================================
  /// CURRENT TOKEN STREAM
  /// =====================================================

  static Stream<DocumentSnapshot> currentTokenStream({
    required String hospitalName,
    required String doctorName,
  }) {
    return firestore
        .collection("hospital_tokens")
        .doc(
          tokenDocId(
            hospitalName: hospitalName,
            doctorName: doctorName,
          ),
        )
        .snapshots();
  }

  /// =====================================================
  /// RUNNING TOKEN NUMBER STREAM
  /// =====================================================

  static Stream<int> runningTokenNumberStream({
    required String hospitalName,
    required String doctorName,
  }) {
    return firestore
        .collection("hospital_tokens")
        .doc(
          tokenDocId(
            hospitalName: hospitalName,
            doctorName: doctorName,
          ),
        )
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) {
        return 0;
      }

      final data = snapshot.data();

      return data?["currentRunningToken"] ?? 0;
    });
  }

  /// =====================================================
  /// PATIENTS AHEAD
  /// =====================================================

  static Future<int> patientsAhead({
    required int tokenNumber,
    required String hospitalName,
    required String doctorName,
  }) async {
    final current = await getCurrentRunningToken(
      hospitalName: hospitalName,
      doctorName: doctorName,
    );

    int ahead = tokenNumber - current;

    if (ahead < 0) {
      ahead = 0;
    }

    return ahead;
  }

  /// =====================================================
  /// ESTIMATED WAIT
  /// =====================================================

  static Future<int> estimatedWait({
    required int tokenNumber,
    required String hospitalName,
    required String doctorName,
  }) async {
    final ahead = await patientsAhead(
      tokenNumber: tokenNumber,
      hospitalName: hospitalName,
      doctorName: doctorName,
    );

    return ahead * 4;
  }

  /// =====================================================
  /// IS TURN NEAR
  /// =====================================================

  static Future<bool> isTurnNear({
    required int tokenNumber,
    required String hospitalName,
    required String doctorName,
  }) async {
    final ahead = await patientsAhead(
      tokenNumber: tokenNumber,
      hospitalName: hospitalName,
      doctorName: doctorName,
    );

    return ahead <= 1;
  }

  /// =====================================================
  /// AUTO UPDATE TOKEN STATUS
  /// =====================================================

  static Future<void> autoUpdateTokenStatus({
    required String bookingId,
    required int tokenNumber,
    required String hospitalName,
    required String doctorName,
  }) async {
    try {
      final current = await getCurrentRunningToken(
        hospitalName: hospitalName,
        doctorName: doctorName,
      );

      String status = "waiting";

      if (current == tokenNumber) {
        status = "ongoing";
      }

      if (current > tokenNumber) {
        status = "completed";
      }

      await firestore
          .collection(
            "booked_tokens",
          )
          .doc(bookingId)
          .update({
        "status": status,
      });
    } catch (e) {
      //
    }
  }

  /// =====================================================
  /// COMPLETE TOKEN
  /// =====================================================

  static Future<void> completeToken({
    required String bookingId,
  }) async {
    await firestore
        .collection(
          "booked_tokens",
        )
        .doc(bookingId)
        .update({
      "status": "completed",
      "completedAt": Timestamp.now(),
    });
  }

  /// =====================================================
  /// CANCEL TOKEN
  /// =====================================================

  static Future<void> cancelToken({
    required String bookingId,
  }) async {
    await firestore
        .collection(
          "booked_tokens",
        )
        .doc(bookingId)
        .update({
      "status": "cancelled",
      "cancelledAt": Timestamp.now(),
    });
  }

  /// =====================================================
  /// SKIP TOKEN
  /// =====================================================

  static Future<void> skipToken({
    required String bookingId,
  }) async {
    await firestore
        .collection(
          "booked_tokens",
        )
        .doc(bookingId)
        .update({
      "status": "skipped",
      "skippedAt": Timestamp.now(),
    });
  }

  /// =====================================================
  /// USER TOKENS STREAM
  /// =====================================================

  static Stream<QuerySnapshot> userTokensStream({
    required String userId,
  }) {
    return firestore
        .collection(
          "booked_tokens",
        )
        .where(
          "userId",
          isEqualTo: userId,
        )
        .orderBy(
          "createdAt",
          descending: true,
        )
        .snapshots();
  }

  /// =====================================================
  /// BOOK TOKEN
  /// =====================================================

  static Future<void> bookToken({
    required String hospitalName,
    required String doctorName,
    required String slotName,
    required String patientName,
    required String userEmail,
    required String userId,
  }) async {
    final tokenNumber = await generateNextToken(
      hospitalName: hospitalName,
      doctorName: doctorName,
    );

    await firestore
        .collection(
      "booked_tokens",
    )
        .add({
      "hospitalName": hospitalName,
      "doctorName": doctorName,
      "slotName": slotName,
      "patientName": patientName,
      "userEmail": userEmail,
      "userId": userId,
      "tokenNumber": tokenNumber,
      "status": "waiting",
      "createdAt": Timestamp.now(),
    });
  }
}
