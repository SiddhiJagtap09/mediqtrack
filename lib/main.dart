// FILE: lib/main.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screens/splash_screen.dart';
import 'screens/admin_queue_screen.dart';
import 'screens/my_token_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// FIREBASE
  await Firebase.initializeApp();

  /// NOTIFICATION PERMISSIONS
  await Permission.notification.request();

  await Permission.scheduleExactAlarm.request();

  /// NOTIFICATION INIT
  await NotificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MediQTrack',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xfff5f5f5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const SplashScreen(),
      routes: {
        "/myToken": (context) => const MyTokenScreen(),
        "/adminQueue": (context) => const AdminQueueScreen(
              hospitalName: "City Hospital",
              doctorName: "Dr. Sharma",
            ),
      },
    );
  }
}
