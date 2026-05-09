// FILE: lib/screens/my_token_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../services/token_service.dart';

class MyTokenScreen extends StatefulWidget {
  const MyTokenScreen({super.key});

  @override
  State<MyTokenScreen> createState() => _MyTokenScreenState();
}

class _MyTokenScreenState extends State<MyTokenScreen> {
  final Set<String> monitoredTokens = {};

  @override
  void dispose() {
    NotificationService.stopTokenMonitoring();

    super.dispose();
  }

  Widget infoCard(
    String title,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(
          0.08,
        ),
        borderRadius: BorderRadius.circular(
          20,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color statusColor(
    String status,
  ) {
    switch (status) {
      case "completed":
        return Colors.green;

      case "ongoing":
        return Colors.blue;

      case "cancelled":
        return Colors.red;

      case "skipped":
        return Colors.redAccent;

      default:
        return Colors.orange;
    }
  }

  String liveStatusMessage({
    required String status,
    required int patientsAhead,
  }) {
    if (status == "completed") {
      return "Consultation Completed";
    }

    if (status == "cancelled") {
      return "Token Cancelled";
    }

    if (status == "ongoing") {
      return "Your Turn is Running";
    }

    if (patientsAhead <= 2) {
      return "Your Turn is Near";
    }

    return "Waiting for Queue";
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xfff6f4fb),
      appBar: AppBar(
        backgroundColor: const Color(
          0xfff6f4fb,
        ),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "My Tokens",
          style: TextStyle(
            color: Colors.black,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection(
              "booked_tokens",
            )
            .where(
              "userId",
              isEqualTo: currentUser?.uid,
            )
            .orderBy(
              "createdAt",
              descending: true,
            )
            .snapshots(),
        builder: (
          context,
          snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.confirmation_number_outlined,
                    size: 90,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
                    "No Tokens Booked Yet",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            );
          }

          final tokens = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(
              18,
            ),
            itemCount: tokens.length,
            itemBuilder: (
              context,
              index,
            ) {
              final tokenDoc = tokens[index];

              final data = tokenDoc.data() as Map<String, dynamic>;

              final doctorName = data["doctorName"] ?? "";

              final hospitalName = data["hospitalName"] ?? "";

              final slotName = data["slotName"] ?? "";

              final slotTime = data["slotTime"] ?? "";

              final tokenNumber = data["tokenNumber"] ?? 0;

              final status = data["status"] ?? "waiting";

              final date = data["date"] ?? "";

              final patientName = data["patientName"] ?? "";

              final monitorKey = "$doctorName-$tokenNumber";

              if (!monitoredTokens.contains(
                monitorKey,
              )) {
                monitoredTokens.add(
                  monitorKey,
                );

                NotificationService.monitorTokenQueue(
                  hospitalName: hospitalName,
                  doctorName: doctorName,
                  tokenNumber: tokenNumber,
                );
              }

              return StreamBuilder<int>(
                stream: TokenService.runningTokenNumberStream(
                  hospitalName: hospitalName,
                  doctorName: doctorName,
                ),
                builder: (
                  context,
                  tokenSnapshot,
                ) {
                  int currentRunningToken = tokenSnapshot.data ?? 0;

                  int patientsAhead = tokenNumber - currentRunningToken;

                  if (patientsAhead < 0) {
                    patientsAhead = 0;
                  }

                  int estimatedWait = patientsAhead * 5;

                  String liveMessage = liveStatusMessage(
                    status: status,
                    patientsAhead: patientsAhead,
                  );

                  return Container(
                    margin: const EdgeInsets.only(
                      bottom: 22,
                    ),
                    padding: const EdgeInsets.all(
                      22,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        30,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(
                            0.05,
                          ),
                          blurRadius: 14,
                          offset: const Offset(
                            0,
                            6,
                          ),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// HEADER
                        Row(
                          children: [
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color: Colors.deepPurple.withOpacity(
                                  0.1,
                                ),
                                borderRadius: BorderRadius.circular(
                                  22,
                                ),
                              ),
                              child: const Icon(
                                Icons.local_hospital_rounded,
                                color: Colors.deepPurple,
                                size: 40,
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
                                    doctorName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 4,
                                  ),
                                  Text(
                                    hospitalName,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 4,
                                  ),
                                  Text(
                                    slotName,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        /// PATIENT NAME
                        Text(
                          patientName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        /// TOKEN CARD
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(
                            20,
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
                              24,
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                "Your Token",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Text(
                                "A-$tokenNumber",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 42,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Text(
                                slotTime,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        /// INFO ROW 1
                        Row(
                          children: [
                            Expanded(
                              child: infoCard(
                                "Current",
                                "A-$currentRunningToken",
                                Colors.blue,
                              ),
                            ),
                            const SizedBox(
                              width: 12,
                            ),
                            Expanded(
                              child: infoCard(
                                "Ahead",
                                "$patientsAhead",
                                Colors.orange,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        /// INFO ROW 2
                        Row(
                          children: [
                            Expanded(
                              child: infoCard(
                                "Wait",
                                "$estimatedWait min",
                                Colors.green,
                              ),
                            ),
                            const SizedBox(
                              width: 12,
                            ),
                            Expanded(
                              child: infoCard(
                                "Status",
                                status.toUpperCase(),
                                statusColor(
                                  status,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        /// LIVE STATUS
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(
                            16,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor(
                              status,
                            ).withOpacity(
                              0.08,
                            ),
                            borderRadius: BorderRadius.circular(
                              18,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.notifications_active_rounded,
                                color: statusColor(
                                  status,
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                child: Text(
                                  liveMessage,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: statusColor(
                                      status,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        /// DATE
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_month_rounded,
                              color: Colors.grey.shade600,
                              size: 20,
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            Text(
                              date,
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),

                        /// CANCEL BUTTON
                        if (status == "waiting") ...[
                          const SizedBox(
                            height: 22,
                          ),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    18,
                                  ),
                                ),
                              ),
                              onPressed: () async {
                                await TokenService.cancelToken(
                                  bookingId: tokenDoc.id,
                                );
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
                        ],
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
