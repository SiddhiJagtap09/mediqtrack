// FILE: lib/screens/admin_queue_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/token_service.dart';

class AdminQueueScreen extends StatefulWidget {
  final String hospitalName;
  final String doctorName;

  const AdminQueueScreen({
    super.key,
    required this.hospitalName,
    required this.doctorName,
  });

  @override
  State<AdminQueueScreen> createState() => _AdminQueueScreenState();
}

class _AdminQueueScreenState extends State<AdminQueueScreen> {
  bool isLoading = false;

  /// =========================
  /// MOVE NEXT TOKEN
  /// =========================

  Future<void> moveToNextToken() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      final currentRunning = await TokenService.getCurrentRunningToken(
        hospitalName: widget.hospitalName,
        doctorName: widget.doctorName,
      );

      /// COMPLETE CURRENT TOKEN
      if (currentRunning > 0) {
        final currentTokenQuery = await FirebaseFirestore.instance
            .collection(
              "booked_tokens",
            )
            .where(
              "hospitalName",
              isEqualTo: widget.hospitalName,
            )
            .where(
              "doctorName",
              isEqualTo: widget.doctorName,
            )
            .where(
              "tokenNumber",
              isEqualTo: currentRunning,
            )
            .limit(1)
            .get();

        if (currentTokenQuery.docs.isNotEmpty) {
          await TokenService.completeToken(
            bookingId: currentTokenQuery.docs.first.id,
          );
        }
      }

      /// FIND NEXT WAITING TOKEN
      final waitingSnapshot = await FirebaseFirestore.instance
          .collection(
            "booked_tokens",
          )
          .where(
            "hospitalName",
            isEqualTo: widget.hospitalName,
          )
          .where(
            "doctorName",
            isEqualTo: widget.doctorName,
          )
          .where(
            "status",
            isEqualTo: "waiting",
          )
          .orderBy(
            "tokenNumber",
          )
          .limit(1)
          .get();

      if (waitingSnapshot.docs.isEmpty) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "No waiting tokens left",
            ),
          ),
        );

        setState(() {
          isLoading = false;
        });

        return;
      }

      final nextDoc = waitingSnapshot.docs.first;

      final nextData = nextDoc.data();

      final nextToken = nextData["tokenNumber"];

      /// START NEXT TOKEN
      await FirebaseFirestore.instance
          .collection(
            "booked_tokens",
          )
          .doc(nextDoc.id)
          .update({
        "status": "ongoing",
      });

      /// UPDATE CURRENT RUNNING TOKEN
      await TokenService.updateCurrentRunningToken(
        hospitalName: widget.hospitalName,
        doctorName: widget.doctorName,
        tokenNumber: nextToken,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Now Running: A-$nextToken",
          ),
        ),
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

  /// =========================
  /// SKIP TOKEN
  /// =========================

  Future<void> skipToken({
    required String bookingId,
  }) async {
    await TokenService.skipToken(
      bookingId: bookingId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Token Skipped",
        ),
      ),
    );
  }

  /// =========================
  /// COMPLETE TOKEN
  /// =========================

  Future<void> completeToken({
    required String bookingId,
  }) async {
    await TokenService.completeToken(
      bookingId: bookingId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Consultation Completed",
        ),
      ),
    );
  }

  /// =========================
  /// STATUS COLORS
  /// =========================

  Color statusColor(
    String status,
  ) {
    switch (status) {
      case "completed":
        return Colors.green;

      case "ongoing":
        return Colors.orange;

      case "cancelled":
        return Colors.red;

      case "skipped":
        return Colors.blueGrey;

      default:
        return Colors.deepPurple;
    }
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
        title: Column(
          children: [
            Text(
              widget.doctorName,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 4,
            ),
            Text(
              widget.hospitalName,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        elevation: 4,
        onPressed: moveToNextToken,
        icon: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
              ),
        label: const Text(
          "Next Token",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: Column(
        children: [
          /// CURRENT TOKEN CARD
          StreamBuilder<DocumentSnapshot>(
            stream: TokenService.currentTokenStream(
              hospitalName: widget.hospitalName,
              doctorName: widget.doctorName,
            ),
            builder: (
              context,
              snapshot,
            ) {
              int currentToken = 0;

              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;

                currentToken = data["currentRunningToken"] ?? 0;
              }

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.all(
                  18,
                ),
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
                    32,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withValues(
                        alpha: 0.25,
                      ),
                      blurRadius: 18,
                      offset: const Offset(
                        0,
                        8,
                      ),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      "Currently Running",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(
                      height: 14,
                    ),
                    Text(
                      currentToken == 0 ? "Waiting..." : "A-$currentToken",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          /// TOKEN LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection(
                    "booked_tokens",
                  )
                  .where(
                    "hospitalName",
                    isEqualTo: widget.hospitalName,
                  )
                  .where(
                    "doctorName",
                    isEqualTo: widget.doctorName,
                  )
                  .orderBy(
                    "tokenNumber",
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
                  return const Center(
                    child: Text(
                      "No Tokens Yet",
                    ),
                  );
                }

                final tokens = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  itemCount: tokens.length,
                  itemBuilder: (
                    context,
                    index,
                  ) {
                    final tokenDoc = tokens[index];

                    final data = tokenDoc.data() as Map<String, dynamic>;

                    final patientName = data["patientName"] ?? "";

                    final tokenNumber = data["tokenNumber"] ?? 0;

                    final status = data["status"] ?? "waiting";

                    final slotTime = data["slotTime"] ?? "";

                    return Container(
                      margin: const EdgeInsets.only(
                        bottom: 18,
                      ),
                      padding: const EdgeInsets.all(
                        18,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          26,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: 0.04,
                            ),
                            blurRadius: 10,
                            offset: const Offset(
                              0,
                              4,
                            ),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: statusColor(
                                    status,
                                  ).withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    22,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    "A-$tokenNumber",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: statusColor(
                                        status,
                                      ),
                                    ),
                                  ),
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
                                      patientName,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 6,
                                    ),
                                    Text(
                                      slotTime,
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor(
                                          status,
                                        ).withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          14,
                                        ),
                                      ),
                                      child: Text(
                                        status.toUpperCase(),
                                        style: TextStyle(
                                          color: statusColor(
                                            status,
                                          ),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (status == "waiting" || status == "ongoing") ...[
                            const SizedBox(
                              height: 20,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          18,
                                        ),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                    ),
                                    onPressed: () {
                                      skipToken(
                                        bookingId: tokenDoc.id,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.skip_next_rounded,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      "Skip",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 14,
                                ),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          18,
                                        ),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                    ),
                                    onPressed: () {
                                      completeToken(
                                        bookingId: tokenDoc.id,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      "Complete",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
