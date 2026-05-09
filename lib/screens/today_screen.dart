import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'medicine_detail_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String todayDate() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  bool isTaken(
    Map<String, dynamic> data,
    String key,
  ) {
    final takenMap = Map<String, dynamic>.from(
      data["takenMap"] ?? {},
    );

    return takenMap[key] == true;
  }

  Future<void> updateMedicineStatus({
    required String docId,
    required String key,
    required bool value,
  }) async {
    await firestore.collection("medicines").doc(docId).update({
      "takenMap.$key": value,
      "takenToday": value,
      "lastUpdated": Timestamp.now(),
    });
  }

  Widget timeTile({
    required String time,
    required bool taken,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: taken
            ? const Color(0xffedf8ed)
            : const Color(0xfffaf4e8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: taken
                  ? const Color(0xffdff4df)
                  : const Color(0xffffefcf),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              taken
                  ? Icons.check_circle_rounded
                  : Icons.access_time_rounded,
              color: taken ? Colors.green : Colors.orange,
              size: 30,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  taken ? "Completed" : "Pending",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color:
                        taken ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
          ),

          Checkbox(
            value: taken,
            activeColor: Colors.deepPurple,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            onChanged: (value) async {
              onTap();
            },
          ),
        ],
      ),
    );
  }

  Widget medicineCard(
    Map<String, dynamic> data,
    String docId,
  ) {
    List<Map<String, dynamic>> times = [];

    if (data["time1"] != null &&
        data["time1"].toString().isNotEmpty) {
      times.add({
        "label": data["time1"],
        "key": "${todayDate()}_time1",
      });
    }

    if (data["time2"] != null &&
        data["time2"].toString().isNotEmpty) {
      times.add({
        "label": data["time2"],
        "key": "${todayDate()}_time2",
      });
    }

    if (data["time3"] != null &&
        data["time3"].toString().isNotEmpty) {
      times.add({
        "label": data["time3"],
        "key": "${todayDate()}_time3",
      });
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        children: [
          Row(
            children: [
              /// MEDICINE IMAGE
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: const Color(0xfff3effb),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),

                  child: data["imageUrl"] != null &&
                          data["imageUrl"]
                              .toString()
                              .isNotEmpty
                      ? Image.network(
                          data["imageUrl"],
                          fit: BoxFit.cover,

                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return const Center(
                              child: Icon(
                                Icons.medication_rounded,
                                size: 38,
                                color: Colors.deepPurple,
                              ),
                            );
                          },
                        )
                      : const Center(
                          child: Icon(
                            Icons.medication_rounded,
                            size: 38,
                            color: Colors.deepPurple,
                          ),
                        ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      data["name"] ?? "",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      data["meal"] ?? "",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MedicineDetailScreen(
                        medicineId: docId,
                      ),
                    ),
                  );
                },
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 24,
                ),
              ),
            ],
          ),

          ...times.map(
            (item) {
              final taken = isTaken(
                data,
                item["key"],
              );

              return timeTile(
                time: item["label"],
                taken: taken,
                onTap: () async {
                  await updateMedicineStatus(
                    docId: docId,
                    key: item["key"],
                    value: !taken,
                  );

                  setState(() {});
                },
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f4fb),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 26,
                    ),
                  ),

                  const SizedBox(width: 14),

                  const Text(
                    "Today's Medicines",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text(
                DateFormat('dd MMM yyyy').format(
                  DateTime.now(),
                ),

                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: firestore
                      .collection("medicines")
                      .snapshots(),

                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child:
                            CircularProgressIndicator(),
                      );
                    }

                    if (!snapshot.hasData ||
                        snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text(
                          "No medicines added",
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                      );
                    }

                    final docs =
                        snapshot.data!.docs;

                    return ListView.builder(
                      padding: const EdgeInsets.only(
                        bottom: 20,
                      ),

                      itemCount: docs.length,

                      itemBuilder:
                          (context, index) {
                        final data = docs[index]
                                .data()
                            as Map<String, dynamic>;

                        return medicineCard(
                          data,
                          docs[index].id,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}