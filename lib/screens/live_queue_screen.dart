// FILE: lib/screens/live_queue_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/token_service.dart';

class LiveQueueScreen extends StatelessWidget {
  final String bookingId;
  final String hospitalName;
  final String doctorName;
  final int tokenNumber;

  const LiveQueueScreen({
    super.key,
    required this.bookingId,
    required this.hospitalName,
    required this.doctorName,
    required this.tokenNumber,
  });

  Color statusColor(String status) {
    switch (status) {
      case "completed":
        return Colors.green;

      case "ongoing":
        return Colors.orange;

      case "cancelled":
        return Colors.red;

      default:
        return Colors.deepPurple;
    }
  }

  IconData statusIcon(String status) {
    switch (status) {
      case "completed":
        return Icons.check_circle;

      case "ongoing":
        return Icons.local_hospital;

      case "cancelled":
        return Icons.cancel;

      default:
        return Icons.access_time_filled;
    }
  }

  String statusMessage(String status) {
    switch (status) {
      case "waiting":
        return "Please wait for your consultation";

      case "ongoing":
        return "Doctor is ready for you";

      case "completed":
        return "Consultation completed";

      case "cancelled":
        return "Token cancelled";

      default:
        return "Queue Active";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f4fb),
      appBar: AppBar(
        backgroundColor: const Color(
          0xfff6f4fb,
        ),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Live Queue",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection(
              "booked_tokens",
            )
            .doc(bookingId)
            .snapshots(),
        builder: (
          context,
          bookingSnapshot,
        ) {
          if (!bookingSnapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!bookingSnapshot.data!.exists) {
            return const Center(
              child: Text(
                "Token not found",
              ),
            );
          }

          final booking = bookingSnapshot.data!.data() as Map<String, dynamic>;

          final status =
              (booking["status"] ?? "waiting").toString().toLowerCase();
          final patientName = booking["patientName"] ?? "";

          final slotTime = booking["slotTime"] ?? "";

          return StreamBuilder<DocumentSnapshot>(
            stream: TokenService.currentTokenStream(
              hospitalName: hospitalName,
              doctorName: doctorName,
            ),
            builder: (
              context,
              queueSnapshot,
            ) {
              /// DEMO CURRENT RUNNING TOKEN
              int currentRunning = tokenNumber - 1;

              /// PREVENT NEGATIVE TOKEN
              if (currentRunning < 1) {
                currentRunning = 1;
              }

              /// PATIENTS AHEAD
              int patientsAhead = tokenNumber - currentRunning;

              if (patientsAhead < 0) {
                patientsAhead = 0;
              }

              /// WAIT TIME
              int estimatedWait = patientsAhead * 7;

              /// PROGRESS
              double progress = currentRunning / tokenNumber;

              progress = progress.clamp(
                0.0,
                1.0,
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.all(
                  20,
                ),
                child: Column(
                  children: [
                    /// TOKEN CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(
                        28,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(
                              0xff6A0DAD,
                            ),
                            Color(
                              0xff8F5BFF,
                            ),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(
                          36,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withValues(
                              alpha: 0.25,
                            ),
                            blurRadius: 18,
                            offset: const Offset(
                              0,
                              10,
                            ),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.qr_code_2_rounded,
                            color: Colors.white,
                            size: 74,
                          ),
                          const SizedBox(
                            height: 18,
                          ),
                          const Text(
                            "Your Token",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Text(
                            "A-$tokenNumber",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 62,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(
                            height: 22,
                          ),
                          Text(
                            patientName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Text(
                            doctorName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(
                            height: 6,
                          ),
                          Text(
                            hospitalName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(
                            height: 24,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(
                                22,
                              ),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 24,
                    ),

                    /// PROGRESS
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(
                        22,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          28,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Queue Progress",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(
                            height: 18,
                          ),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              20,
                            ),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 16,
                              backgroundColor: Colors.grey.shade300,
                              valueColor: const AlwaysStoppedAnimation(
                                Colors.deepPurple,
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 14,
                          ),
                          Text(
                            "Current Running Token: A-$currentRunning",
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    /// INFO CARDS
                    Row(
                      children: [
                        Expanded(
                          child: infoCard(
                            title: "Patients Ahead",
                            value: "$patientsAhead",
                            icon: Icons.people,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(
                          width: 16,
                        ),
                        Expanded(
                          child: infoCard(
                            title: "Wait Time",
                            value: "$estimatedWait min",
                            icon: Icons.timer,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    /// SLOT CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(
                        22,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          28,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.withValues(
                                alpha: 0.10,
                              ),
                              borderRadius: BorderRadius.circular(
                                20,
                              ),
                            ),
                            child: const Icon(
                              Icons.schedule_rounded,
                              color: Colors.deepPurple,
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
                                const Text(
                                  "Consultation Slot",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(
                                  height: 6,
                                ),
                                Text(
                                  slotTime,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    /// STATUS CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(
                        24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          28,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            statusIcon(
                              status,
                            ),
                            size: 74,
                            color: statusColor(
                              status,
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Text(
                            status.toUpperCase(),
                            style: TextStyle(
                              color: statusColor(
                                status,
                              ),
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(
                            height: 12,
                          ),
                          Text(
                            statusMessage(
                              status,
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 30,
                    ),

                    /// CANCEL BUTTON
                    if (status == "waiting")
                      SafeArea(
                        child: SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  22,
                                ),
                              ),
                            ),
                            onPressed: () async {
                              await TokenService.cancelToken(
                                bookingId: bookingId,
                              );

                              if (context.mounted) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Token Cancelled",
                                    ),
                                  ),
                                );

                                Navigator.pop(
                                  context,
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "Cancel Token",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(
                      height: 30,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget infoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(
        20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          24,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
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
              size: 32,
            ),
          ),
          const SizedBox(
            height: 16,
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(
            height: 6,
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
