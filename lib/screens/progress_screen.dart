import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final List<String> weekDays = [
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
  ];

  String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  List<DateTime> getWeekDates() {
    final now = DateTime.now();

    return List.generate(
      7,
      (index) {
        return now.subtract(
          Duration(days: now.weekday - 1 - index),
        );
      },
    );
  }

  List<String> getMedicineTimes(
    Map<String, dynamic> data,
  ) {
    List<String> times = [];

    if (data["time1"] != null && data["time1"].toString().isNotEmpty) {
      times.add("time1");
    }

    if (data["time2"] != null && data["time2"].toString().isNotEmpty) {
      times.add("time2");
    }

    if (data["time3"] != null && data["time3"].toString().isNotEmpty) {
      times.add("time3");
    }

    return times;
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

  bool isMissed(
    Map<String, dynamic> data,
    String key,
  ) {
    final takenMap = Map<String, dynamic>.from(
      data["takenMap"] ?? {},
    );

    return takenMap[key] == false;
  }

  Widget buildStatusCircle({
    required bool taken,
    required bool missed,
  }) {
    if (taken) {
      return Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: Color(0xff25d366),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check,
          color: Colors.white,
          size: 20,
        ),
      );
    }

    if (missed) {
      return Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.close,
          color: Colors.grey,
          size: 20,
        ),
      );
    }

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget buildDayColumn({
    required String day,
    required List<Widget> circles,
    required bool isToday,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: isToday ? Colors.brown : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              day,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isToday ? Colors.white : Colors.grey.shade700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Column(
            children: circles
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: e,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget medicineCard(
    Map<String, dynamic> data,
  ) {
    final weekDates = getWeekDates();

    final medicineTimes = getMedicineTimes(data);

    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data["name"] ?? "",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                "Last 7 days",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
              7,
              (index) {
                final dayDate = weekDates[index];

                final date = formatDate(dayDate);

                final today = DateTime.now().weekday - 1;

                List<Widget> circles = [];

                for (String timeKey in medicineTimes) {
                  final key = "${date}_$timeKey";

                  final taken = isTaken(data, key);

                  final missed = isMissed(data, key);

                  circles.add(
                    buildStatusCircle(
                      taken: taken,
                      missed: missed,
                    ),
                  );
                }

                return buildDayColumn(
                  day: weekDays[index],
                  circles: circles,
                  isToday: today == index,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget travelCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xfffdf4df),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          const Text(
            "Plan your medications for travel",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            "Heading on a trip?\nLet us help you pack medicines.",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 26),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xfff7efff),
              foregroundColor: Colors.deepPurple,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 38,
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
            child: const Text(
              "Plan now",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> showCalendarPopup() async {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f6f6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: const BackButton(),
        title: const Text(
          "Progress",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: showCalendarPopup,
            icon: const Icon(
              Icons.calendar_month_rounded,
              size: 32,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("medicines")
            .orderBy(
              "createdAt",
              descending: true,
            )
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                "CHARTS",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 20),
              ...docs.map(
                (doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  return medicineCard(data);
                },
              ),
              const SizedBox(height: 10),
              travelCard(),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }
}
