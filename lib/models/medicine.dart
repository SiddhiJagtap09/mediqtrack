import 'package:cloud_firestore/cloud_firestore.dart';

class Medicine {
  final String medicineId;

  final String name;

  final String stock;

  final String days;

  final String dosage;

  final String meal;

  final String time1;

  final int time1Hour;

  final int time1Minute;

  final String time2;

  final int time2Hour;

  final int time2Minute;

  final String expiry;

  final String imagePath;

  final List<dynamic> notificationIds;

  final bool takenToday;

  final int completed;

  final int missed;

  final Map<String, dynamic> takenMap;

  final Timestamp createdAt;

  Medicine({
    required this.medicineId,
    required this.name,
    required this.stock,
    required this.days,
    required this.dosage,
    required this.meal,
    required this.time1,
    required this.time1Hour,
    required this.time1Minute,
    required this.time2,
    required this.time2Hour,
    required this.time2Minute,
    required this.expiry,
    required this.imagePath,
    required this.notificationIds,
    required this.takenToday,
    required this.completed,
    required this.missed,
    required this.takenMap,
    required this.createdAt,
  });

  factory Medicine.fromMap(
    Map<String, dynamic> map,
  ) {
    return Medicine(
      medicineId: map["medicineId"] ?? "",
      name: map["name"] ?? "",
      stock: map["stock"]?.toString() ?? "0",
      days: map["days"]?.toString() ?? "0",
      dosage: map["dosage"]?.toString() ?? "1",
      meal: map["meal"] ?? "",
      time1: map["time1"] ?? "",
      time1Hour: map["time1_hour"] ?? 0,
      time1Minute: map["time1_min"] ?? 0,
      time2: map["time2"] ?? "",
      time2Hour: map["time2_hour"] ?? 0,
      time2Minute: map["time2_min"] ?? 0,
      expiry: map["expiry"] ?? "",
      imagePath: map["imagePath"] ?? "",
      notificationIds: map["notificationIds"] ?? [],
      takenToday: map["takenToday"] ?? false,
      completed: map["completed"] ?? 0,
      missed: map["missed"] ?? 0,
      takenMap: Map<String, dynamic>.from(
        map["takenMap"] ?? {},
      ),
      createdAt: map["createdAt"] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "medicineId": medicineId,
      "name": name,
      "stock": stock,
      "days": days,
      "dosage": dosage,
      "meal": meal,
      "time1": time1,
      "time1_hour": time1Hour,
      "time1_min": time1Minute,
      "time2": time2,
      "time2_hour": time2Hour,
      "time2_min": time2Minute,
      "expiry": expiry,
      "imagePath": imagePath,
      "notificationIds": notificationIds,
      "takenToday": takenToday,
      "completed": completed,
      "missed": missed,
      "takenMap": takenMap,
      "createdAt": createdAt,
    };
  }

  Medicine copyWith({
    String? medicineId,
    String? name,
    String? stock,
    String? days,
    String? dosage,
    String? meal,
    String? time1,
    int? time1Hour,
    int? time1Minute,
    String? time2,
    int? time2Hour,
    int? time2Minute,
    String? expiry,
    String? imagePath,
    List<dynamic>? notificationIds,
    bool? takenToday,
    int? completed,
    int? missed,
    Map<String, dynamic>? takenMap,
    Timestamp? createdAt,
  }) {
    return Medicine(
      medicineId: medicineId ?? this.medicineId,
      name: name ?? this.name,
      stock: stock ?? this.stock,
      days: days ?? this.days,
      dosage: dosage ?? this.dosage,
      meal: meal ?? this.meal,
      time1: time1 ?? this.time1,
      time1Hour: time1Hour ?? this.time1Hour,
      time1Minute: time1Minute ?? this.time1Minute,
      time2: time2 ?? this.time2,
      time2Hour: time2Hour ?? this.time2Hour,
      time2Minute: time2Minute ?? this.time2Minute,
      expiry: expiry ?? this.expiry,
      imagePath: imagePath ?? this.imagePath,
      notificationIds: notificationIds ?? this.notificationIds,
      takenToday: takenToday ?? this.takenToday,
      completed: completed ?? this.completed,
      missed: missed ?? this.missed,
      takenMap: takenMap ?? this.takenMap,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
