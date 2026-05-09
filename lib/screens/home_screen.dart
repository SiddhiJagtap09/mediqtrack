// FILE: lib/screens/home_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:mediqtrack/screens/profile_screen.dart';
import 'package:mediqtrack/screens/hospital_screen.dart';
import 'package:mediqtrack/screens/prescription_screen.dart';
import 'package:mediqtrack/screens/medicine_main_screen.dart';
import 'package:mediqtrack/screens/my_token_screen.dart';
import 'package:mediqtrack/screens/admin_queue_screen.dart';
import 'package:mediqtrack/screens/login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget featureCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required Widget screen,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => screen,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(
          bottom: 18,
        ),
        padding: const EdgeInsets.all(
          20,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(
            30,
          ),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withValues(
                alpha: 0.22,
              ),
              blurRadius: 14,
              offset: const Offset(
                0,
                8,
              ),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: Colors.white.withValues(
                  alpha: 0.16,
                ),
                borderRadius: BorderRadius.circular(
                  24,
                ),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 38,
              ),
            ),
            const SizedBox(
              width: 18,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    height: 7,
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget quickButton({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required Widget screen,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => screen,
            ),
          );
        },
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(
              26,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: 0.05,
                ),
                blurRadius: 10,
                offset: const Offset(
                  0,
                  5,
                ),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(
                    18,
                  ),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 30,
                ),
              ),
              const SizedBox(
                height: 12,
              ),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final user = FirebaseAuth.instance.currentUser;

    final userName = user?.displayName ?? user?.email?.split("@")[0] ?? "User";

    return Scaffold(
      backgroundColor: const Color(0xfff6f6f6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(
                  24,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(
                        0xff673ab7,
                      ),
                      Color(
                        0xff8e67ff,
                      ),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(
                    34,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        /// PROFILE BUTTON
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProfileScreen(),
                              ),
                            );
                          },
                          child: Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(
                                alpha: 0.16,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                        ),

                        const Spacer(),

                        /// LOGOUT BUTTON
                        IconButton(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();

                            if (context.mounted) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                                (route) => false,
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.logout,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 24,
                    ),
                    Text(
                      "Hello, $userName 👋",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    const Text(
                      "Manage medicines, prescriptions and live hospital queues easily.",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 28,
              ),

              /// QUICK ACTIONS
              const Text(
                "Quick Actions",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              Row(
                children: [
                  quickButton(
                    context: context,
                    title: "My Tokens",
                    icon: Icons.confirmation_number_rounded,
                    color: Colors.deepPurple,
                    screen: const MyTokenScreen(),
                  ),
                  const SizedBox(
                    width: 16,
                  ),
                  quickButton(
                    context: context,
                    title: "Admin Queue",
                    icon: Icons.admin_panel_settings_rounded,
                    color: Colors.red,
                    screen: const AdminQueueScreen(
                      hospitalName: "City Hospital",
                      doctorName: "Dr. Sharma",
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 30,
              ),

              /// FEATURES
              const Text(
                "Healthcare Features",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              featureCard(
                context: context,
                title: "Medicine Tracker",
                subtitle: "Track daily medicines, progress and reminders",
                icon: Icons.medication_rounded,
                gradientColors: const [
                  Color(0xff673ab7),
                  Color(0xff7c4dff),
                ],
                screen: const MedicineMainScreen(),
              ),

              featureCard(
                context: context,
                title: "Prescriptions",
                subtitle: "Upload and manage prescriptions securely",
                icon: Icons.description_rounded,
                gradientColors: const [
                  Color(0xff1e88e5),
                  Color(0xff42a5f5),
                ],
                screen: const PrescriptionScreen(),
              ),

              featureCard(
                context: context,
                title: "Hospital Queue",
                subtitle: "Book live doctor tokens and track queue realtime",
                icon: Icons.local_hospital_rounded,
                gradientColors: const [
                  Color(0xffff5252),
                  Color(0xffff6e6e),
                ],
                screen: const HospitalScreen(),
              ),

              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
