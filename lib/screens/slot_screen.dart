// FILE: lib/screens/slot_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/token_service.dart';
import 'live_queue_screen.dart';

class SlotScreen extends StatefulWidget {
  final String doctorName;
  final String hospitalName;

  const SlotScreen({
    super.key,
    required this.doctorName,
    required this.hospitalName,
  });

  @override
  State<SlotScreen> createState() => _SlotScreenState();
}

class _SlotScreenState extends State<SlotScreen> {
  bool isLoading = false;

  String patientName = "";
  String patientPhone = "";
  String patientEmail = "";

  final List<Map<String, dynamic>> slots = [
    {
      "title": "Morning Consultation",
      "time": "9:00 AM - 12:00 PM",
      "icon": Icons.wb_sunny_rounded,
      "color": Colors.orange,
    },
    {
      "title": "Evening Consultation",
      "time": "5:00 PM - 8:00 PM",
      "icon": Icons.nightlight_round,
      "color": Colors.deepPurple,
    },
  ];

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;

        patientName =
            "${data["firstName"] ?? ""} ${data["lastName"] ?? ""}".trim();

        patientPhone = data["phone"] ?? "";

        patientEmail = data["email"] ?? user.email ?? "";
      } else {
        patientName = user.displayName ?? user.email?.split("@")[0] ?? "User";

        patientEmail = user.email ?? "";
      }

      setState(() {});
    } catch (e) {
      debugPrint(
        "User Load Error: $e",
      );
    }
  }

  /// =========================
  /// CONFIRM BOOKING SHEET
  /// =========================

  void showBookingSheet(
    Map<String, dynamic> slot,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(
            24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(
                34,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(
                    20,
                  ),
                ),
              ),
              const SizedBox(
                height: 24,
              ),
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: slot["color"].withValues(
                    alpha: 0.12,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  slot["icon"],
                  size: 48,
                  color: slot["color"],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                slot["title"],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                slot["time"],
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(
                height: 26,
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(
                  18,
                ),
                decoration: BoxDecoration(
                  color: const Color(
                    0xfff5f1ff,
                  ),
                  borderRadius: BorderRadius.circular(
                    24,
                  ),
                ),
                child: Column(
                  children: [
                    infoRow(
                      Icons.person,
                      patientName,
                    ),
                    const SizedBox(
                      height: 14,
                    ),
                    infoRow(
                      Icons.local_hospital,
                      widget.doctorName,
                    ),
                    const SizedBox(
                      height: 14,
                    ),
                    infoRow(
                      Icons.access_time,
                      "Estimated wait ~ 4 mins/patient",
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 18,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            18,
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(
                          context,
                        );
                      },
                      child: const Text(
                        "Cancel",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 16,
                  ),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(
                          vertical: 18,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            18,
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(
                          context,
                        );

                        bookToken(
                          slot["title"],
                          slot["time"],
                        );
                      },
                      child: const Text(
                        "Book Token",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 18,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget infoRow(
    IconData icon,
    String text,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.deepPurple,
        ),
        const SizedBox(
          width: 12,
        ),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  /// =========================
  /// BOOK TOKEN
  /// =========================

  Future<void> bookToken(
    String slotName,
    String slotTime,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please login first",
          ),
        ),
      );
      return;
    }

    if (patientName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Profile details missing",
          ),
        ),
      );
      return;
    }

    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      int newToken = await TokenService.generateNextToken(
        hospitalName: widget.hospitalName,
        doctorName: widget.doctorName,
      );

      /// START FROM A-2
      if (newToken < 2) {
        newToken = 2;
      }

      /// 4 MINS PER PATIENT
      int estimatedWait = (newToken - 1) * 4;

      if (estimatedWait < 4) {
        estimatedWait = 4;
      }

      final bookingRef = await TokenService.firestore
          .collection(
        "booked_tokens",
      )
          .add({
        "patientName": patientName,
        "phone": patientPhone,
        "userEmail": patientEmail,
        "userId": user.uid,
        "doctorName": widget.doctorName,
        "hospitalName": widget.hospitalName,
        "slotName": slotName,
        "slotTime": slotTime,
        "tokenNumber": newToken,
        "status": "waiting",
        "estimatedWait": estimatedWait,
        "createdAt": Timestamp.now(),
        "date": DateFormat(
          "dd MMM yyyy",
        ).format(
          DateTime.now(),
        ),
      });

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                32,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(
                24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green,
                    size: 80,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  const Text(
                    "Token Confirmed",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    height: 22,
                  ),
                  Text(
                    "A-$newToken",
                    style: const TextStyle(
                      fontSize: 54,
                      color: Colors.deepPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Text(
                    patientName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  Text(
                    widget.doctorName,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(
                        0xfff5f1ff,
                      ),
                      borderRadius: BorderRadius.circular(
                        18,
                      ),
                    ),
                    child: Text(
                      "Estimated Wait: $estimatedWait mins",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 26,
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            18,
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(
                          context,
                        );

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveQueueScreen(
                              bookingId: bookingRef.id,
                              hospitalName: widget.hospitalName,
                              doctorName: widget.doctorName,
                              tokenNumber: newToken,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        "Open Live Queue",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "Error: $e",
          ),
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  Widget slotCard(
    Map<String, dynamic> slot,
  ) {
    return GestureDetector(
      onTap: () {
        showBookingSheet(
          slot,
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(
            28,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.05,
              ),
              blurRadius: 12,
              offset: const Offset(
                0,
                5,
              ),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: slot["color"].withValues(
                  alpha: 0.12,
                ),
                borderRadius: BorderRadius.circular(
                  22,
                ),
              ),
              child: Icon(
                slot["icon"],
                size: 38,
                color: slot["color"],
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
                    slot["title"],
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    height: 6,
                  ),
                  Text(
                    slot["time"],
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f4fb),
      appBar: AppBar(
        backgroundColor: const Color(
          0xfff6f4fb,
        ),
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.doctorName,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(
          18,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Available Slots",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 8,
            ),
            Text(
              "Book your hospital token instantly",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(
              height: 24,
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(
                18,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  24,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.withValues(
                        alpha: 0.1,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.deepPurple,
                      size: 34,
                    ),
                  ),
                  const SizedBox(
                    width: 16,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patientName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(
                          height: 4,
                        ),
                        Text(
                          patientEmail,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 28,
            ),
            Expanded(
              child: ListView.builder(
                itemCount: slots.length,
                itemBuilder: (
                  context,
                  index,
                ) {
                  return slotCard(
                    slots[index],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
