import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MedicineDetailScreen extends StatefulWidget {
  final String medicineId;

  const MedicineDetailScreen({
    super.key,
    required this.medicineId,
  });

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  Future<void> open1mg(
    String medicineName,
  ) async {
    final url = Uri.parse(
      "https://www.1mg.com/search/all?name=${medicineName.trim()}",
    );

    await launchUrl(
      url,
      mode: LaunchMode.platformDefault,
    );
  }

  Widget infoTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildImage(
    String imagePath,
  ) {
    if (imagePath.isEmpty) {
      return Container(
        height: 260,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Center(
          child: Icon(
            Icons.medication,
            size: 100,
            color: Colors.deepPurple,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Scaffold(
              backgroundColor: Colors.black,
              body: SafeArea(
                child: Stack(
                  children: [
                    Center(
                      child: InteractiveViewer(
                        child: Image.file(
                          File(imagePath),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      child: Hero(
        tag: widget.medicineId,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Image.file(
            File(imagePath),
            width: double.infinity,
            height: 260,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("medicines")
            .doc(widget.medicineId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final name = data["name"] ?? "";
          final stock = data["stock"]?.toString() ?? "0";
          final days = data["days"]?.toString() ?? "0";
          final dosage = data["dosage"]?.toString() ?? "1";
          final meal = data["meal"] ?? "";
          final time1 = data["time1"] ?? "";
          final time2 = data["time2"] ?? "";
          final expiry = data["expiry"] ?? "";
          final imagePath = data["imagePath"] ?? "";

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 330,
                pinned: true,
                backgroundColor: Colors.deepPurple,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  title: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  background: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      18,
                      90,
                      18,
                      18,
                    ),
                    child: buildImage(
                      imagePath,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      infoTile(
                        title: "Stock",
                        value: stock,
                        icon: Icons.inventory_2,
                        color: Colors.orange,
                      ),
                      infoTile(
                        title: "Days Remaining",
                        value: days,
                        icon: Icons.calendar_month,
                        color: Colors.blue,
                      ),
                      infoTile(
                        title: "Dosage",
                        value: "$dosage Time(s)",
                        icon: Icons.medication,
                        color: Colors.green,
                      ),
                      infoTile(
                        title: "Meal Instruction",
                        value: meal,
                        icon: Icons.restaurant,
                        color: Colors.red,
                      ),
                      infoTile(
                        title: "Reminder Time",
                        value: dosage == "2" ? "$time1  •  $time2" : time1,
                        icon: Icons.access_time,
                        color: Colors.deepPurple,
                      ),
                      infoTile(
                        title: "Expiry Date",
                        value: expiry,
                        icon: Icons.warning,
                        color: Colors.pink,
                      ),
                      infoTile(
                        title: "Medicine ID",
                        value: widget.medicineId,
                        icon: Icons.numbers,
                        color: Colors.teal,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Colors.deepPurple,
                              Color(0xff7b4dff),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(
                            24,
                          ),
                        ),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(
                              vertical: 18,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                24,
                              ),
                            ),
                          ),
                          onPressed: () {
                            open1mg(name);
                          },
                          icon: const Icon(
                            Icons.open_in_browser,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "Get Info on 1mg",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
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
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(
                                0.05,
                              ),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Statistics",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(
                                      16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(
                                        0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        18,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          "${data["completed"] ?? 0}",
                                          style: const TextStyle(
                                            fontSize: 28,
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          "Completed",
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(
                                      16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(
                                        0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        18,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          "${data["missed"] ?? 0}",
                                          style: const TextStyle(
                                            fontSize: 28,
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          "Missed",
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
