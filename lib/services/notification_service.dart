// FILE: lib/services/notification_service.dart

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:intl/intl.dart';

import 'package:timezone/data/latest.dart' as tz;

import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
Future<void> notificationTapBackground(
  NotificationResponse response,
) async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  await NotificationService.handleAction(response);
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// PREVENT DUPLICATE ALERTS
  static final Set<String> sentTurnAlerts = {};

  /// MULTIPLE TOKEN MONITORS
  static final Map<String, StreamSubscription> tokenSubscriptions = {};

  /// =========================================================
  /// INIT
  /// =========================================================

  static Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      await Firebase.initializeApp();
    } catch (_) {}

    tz.initializeTimeZones();

    tz.setLocalLocation(
      tz.getLocation(
        'Asia/Kolkata',
      ),
    );

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
    );

    await notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (
        NotificationResponse response,
      ) async {
        await handleAction(
          response,
        );
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    /// PERMISSIONS
    await notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  /// =========================================================
  /// HANDLE NOTIFICATION ACTIONS
  /// =========================================================

  @pragma('vm:entry-point')
  static Future<void> handleAction(
    NotificationResponse response,
  ) async {
    try {
      final payload = response.payload;

      final actionId = response.actionId;

      if (payload == null || payload.isEmpty) {
        return;
      }

      final parts = payload.split("|");

      if (parts.length < 2) {
        return;
      }

      final medicineId = parts[0];

      final timeKey = parts[1];

      final today = DateFormat(
        'yyyy-MM-dd',
      ).format(DateTime.now());

      final mapKey = "${today}_$timeKey";

      final docRef = FirebaseFirestore.instance
          .collection(
            "medicines",
          )
          .doc(
            medicineId,
          );

      final snapshot = await docRef.get();

      if (!snapshot.exists) {
        return;
      }

      final data = snapshot.data() as Map<String, dynamic>;

      int stock = int.tryParse(
            data["stock"]?.toString() ?? "0",
          ) ??
          0;

      int completed = data["completed"] ?? 0;

      int missed = data["missed"] ?? 0;

      final takenMap = Map<String, dynamic>.from(
        data["takenMap"] ?? {},
      );

      /// CONFIRM
      if (actionId == "confirm") {
        if (takenMap[mapKey] == true) {
          return;
        }

        if (stock > 0) {
          stock--;
        }

        completed++;

        await docRef.update({
          "takenMap.$mapKey": true,
          "takenToday": true,
          "completed": completed,
          "stock": stock.toString(),
          "lastAction": "confirmed",
          "lastUpdated": Timestamp.now(),
        });

        if (stock <= 2) {
          await showLowStockAlert(
            data["name"] ?? "Medicine",
          );
        }
      }

      /// SKIP
      else if (actionId == "skip") {
        missed++;

        await docRef.update({
          "takenMap.$mapKey": false,
          "takenToday": false,
          "missed": missed,
          "lastAction": "skipped",
          "lastUpdated": Timestamp.now(),
        });
      }

      /// SNOOZE
      else if (actionId == "snooze") {
        final nextTime = DateTime.now().add(
          const Duration(
            minutes: 10,
          ),
        );

        await scheduleNotification(
          id: DateTime.now().millisecondsSinceEpoch.remainder(
                100000,
              ),
          hour: nextTime.hour,
          minute: nextTime.minute,
          medicineName: data["name"] ?? "",
          medicineId: medicineId,
          timeKey: timeKey,
        );
      }
    } catch (e) {
      debugPrint(
        "Notification Action Error: $e",
      );
    }
  }

  /// =========================================================
  /// MEDICINE NOTIFICATION
  /// =========================================================

  static Future<void> scheduleNotification({
    required int id,
    required int hour,
    required int minute,
    required String medicineName,
    required String medicineId,
    required String timeKey,
  }) async {
    final now = tz.TZDateTime.now(
      tz.local,
    );

    tz.TZDateTime scheduledTime = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledTime.isBefore(
      now,
    )) {
      scheduledTime = scheduledTime.add(
        const Duration(
          days: 1,
        ),
      );
    }

    const androidDetails = AndroidNotificationDetails(
      'medicine_channel',
      'Medicine Reminder',
      channelDescription: 'Medicine Reminder Notifications',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.reminder,
      ticker: 'Medicine Reminder',
      channelShowBadge: true,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'confirm',
          'Confirm',
          showsUserInterface: false,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          'snooze',
          '10 Min Later',
          showsUserInterface: false,
        ),
        AndroidNotificationAction(
          'skip',
          'Skip',
          showsUserInterface: false,
          cancelNotification: true,
        ),
      ],
    );

    await notificationsPlugin.zonedSchedule(
      id,
      "💊 Medicine Reminder",
      "Time to take $medicineName",
      scheduledTime,
      NotificationDetails(
        android: androidDetails,
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: "$medicineId|$timeKey",
    );
  }

  /// =========================================================
  /// LOW STOCK ALERT
  /// =========================================================

  static Future<void> showLowStockAlert(
    String medicineName,
  ) async {
    const androidDetails = AndroidNotificationDetails(
      'low_stock_channel',
      'Low Stock Alerts',
      channelDescription: 'Low Stock Medicine Alerts',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    await notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(
            100000,
          ),
      "⚠️ Low Stock",
      "$medicineName stock is running low",
      const NotificationDetails(
        android: androidDetails,
      ),
    );
  }

  /// =========================================================
  /// TURN NEAR ALERT
  /// =========================================================

  static Future<void> showTurnNearAlert({
    required String doctorName,
    required int tokenNumber,
  }) async {
    final key = "$doctorName-$tokenNumber";

    if (sentTurnAlerts.contains(key)) {
      return;
    }

    sentTurnAlerts.add(key);

    const androidDetails = AndroidNotificationDetails(
      'hospital_queue_channel',
      'Hospital Queue Alerts',
      channelDescription: 'Realtime Queue Notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    await notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(
            100000,
          ),
      "🏥 Your Turn is Near",
      "Token A-$tokenNumber for $doctorName is almost ready.",
      const NotificationDetails(
        android: androidDetails,
      ),
    );
  }

  /// =========================================================
  /// TURN STARTED ALERT
  /// =========================================================

  static Future<void> showTurnStartedAlert({
    required String doctorName,
    required int tokenNumber,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'hospital_queue_started_channel',
      'Hospital Queue Started',
      channelDescription: 'Current Turn Notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    await notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(
            100000,
          ),
      "🩺 Your Turn Started",
      "Doctor $doctorName is now ready for Token A-$tokenNumber",
      const NotificationDetails(
        android: androidDetails,
      ),
    );
  }

  /// =========================================================
  /// REALTIME TOKEN MONITOR
  /// =========================================================

  static void monitorTokenQueue({
    required String hospitalName,
    required String doctorName,
    required int tokenNumber,
  }) {
    final docId = "${hospitalName}_$doctorName".replaceAll(
      " ",
      "_",
    );

    final monitorKey = "$docId-$tokenNumber";

    /// PREVENT DUPLICATE LISTENERS
    if (tokenSubscriptions.containsKey(
      monitorKey,
    )) {
      return;
    }

    final subscription = FirebaseFirestore.instance
        .collection(
          "hospital_tokens",
        )
        .doc(docId)
        .snapshots()
        .listen(
      (
        snapshot,
      ) async {
        if (!snapshot.exists) {
          return;
        }

        final data = snapshot.data();

        int currentToken = (data?["currentRunningToken"] ?? 0).toInt();

        int patientsAhead = tokenNumber - currentToken;

        /// TURN NEAR
        if (patientsAhead <= 2 && patientsAhead >= 0) {
          await showTurnNearAlert(
            doctorName: doctorName,
            tokenNumber: tokenNumber,
          );
        }

        /// TURN STARTED
        if (currentToken == tokenNumber) {
          await showTurnStartedAlert(
            doctorName: doctorName,
            tokenNumber: tokenNumber,
          );
        }
      },
    );

    tokenSubscriptions[monitorKey] = subscription;
  }

  /// =========================================================
  /// STOP TOKEN MONITORING
  /// =========================================================

  static void stopTokenMonitoring() {
    for (final subscription in tokenSubscriptions.values) {
      subscription.cancel();
    }

    tokenSubscriptions.clear();
  }

  /// =========================================================
  /// CANCEL SINGLE
  /// =========================================================

  static Future<void> cancelSingleNotification(
    int id,
  ) async {
    await notificationsPlugin.cancel(id);
  }

  /// =========================================================
  /// CANCEL MULTIPLE
  /// =========================================================

  static Future<void> cancelNotifications(
    List<int> ids,
  ) async {
    for (final id in ids) {
      await notificationsPlugin.cancel(id);
    }
  }

  /// =========================================================
  /// CANCEL ALL
  /// =========================================================

  static Future<void> cancelAllNotifications() async {
    await notificationsPlugin.cancelAll();
  }
}
