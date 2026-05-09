import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../services/notification_service.dart';
import 'medicine_detail_screen.dart';

class MedicineScreen extends StatefulWidget {
  const MedicineScreen({super.key});

  @override
  State<MedicineScreen> createState() => _MedicineScreenState();
}

class _MedicineScreenState extends State<MedicineScreen> {
  final picker = ImagePicker();

  /// SAFE TIME PARSER
  TimeOfDay? parseTime(
    DocumentSnapshot doc,
    String key,
  ) {
    try {
      final data = doc.data() as Map<String, dynamic>;

      if (data.containsKey("${key}_hour")) {
        final hour = data["${key}_hour"];

        final min = data["${key}_min"];

        if (hour != null && min != null) {
          return TimeOfDay(
            hour: hour,
            minute: min,
          );
        }
      }

      if (data[key] != null && data[key] != "") {
        final parsed = DateFormat(
          'hh:mm a',
        ).parse(data[key]);

        return TimeOfDay(
          hour: parsed.hour,
          minute: parsed.minute,
        );
      }
    } catch (_) {}

    return null;
  }

  Future<File?> pickImageSheet() async {
    return await showModalBottomSheet<File>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Select Image",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final picked = await picker.pickImage(
                          source: ImageSource.camera,
                        );

                        if (picked != null) {
                          if (!mounted) {
                            return;
                          }

                          Navigator.pop(
                            context,
                            File(picked.path),
                          );
                        }
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 35,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Camera",
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final picked = await picker.pickImage(
                          source: ImageSource.gallery,
                        );

                        if (picked != null) {
                          if (!mounted) {
                            return;
                          }

                          Navigator.pop(
                            context,
                            File(picked.path),
                          );
                        }
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.photo,
                              size: 35,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Gallery",
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> openForm({
    DocumentSnapshot? doc,
  }) async {
    final data = doc?.data() as Map<String, dynamic>?;

    final nameController = TextEditingController(
      text: data?["name"] ?? "",
    );

    final stockController = TextEditingController(
      text: data?["stock"] ?? "",
    );

    final daysController = TextEditingController(
      text: data?["days"] ?? "",
    );

    String dosage = data?["dosage"] ?? "1";

    String meal = data?["meal"] ?? "After Meal";

    TimeOfDay? time1 = doc != null
        ? parseTime(
            doc,
            "time1",
          )
        : null;

    TimeOfDay? time2 = doc != null
        ? parseTime(
            doc,
            "time2",
          )
        : null;

    DateTime? expiry;

    if (data?["expiry"] != null && data?["expiry"] != "") {
      expiry = DateTime.parse(
        data!["expiry"],
      );
    }

    File? image;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.92,
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(
                      context,
                    ).viewInsets.bottom +
                    20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(35),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 6,
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        doc == null ? "Add Medicine" : "Edit Medicine",
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    buildField(
                      controller: nameController,
                      hint: "Medicine Name",
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: buildField(
                            controller: stockController,
                            hint: "Stock",
                            type: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: buildField(
                            controller: daysController,
                            hint: "Days",
                            type: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Meal Instruction",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField(
                      value: meal,
                      decoration: inputDecoration(),
                      borderRadius: BorderRadius.circular(20),
                      items: [
                        "After Meal",
                        "Before Meal",
                      ].map((e) {
                        return DropdownMenuItem(
                          value: e,
                          child: Text(e),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() {
                          meal = value.toString();
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Dosage Per Day",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField(
                      value: dosage,
                      decoration: inputDecoration(),
                      items: [
                        "1",
                        "2",
                      ].map((e) {
                        return DropdownMenuItem(
                          value: e,
                          child: Text(
                            "$e Time",
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() {
                          dosage = value.toString();
                        });
                      },
                    ),
                    const SizedBox(height: 25),
                    buildTimeCard(
                      title: "Time 1",
                      time: time1,
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: time1 ?? TimeOfDay.now(),
                        );

                        if (picked != null) {
                          setStateDialog(
                            () {
                              time1 = picked;
                            },
                          );
                        }
                      },
                    ),
                    if (dosage == "2") const SizedBox(height: 18),
                    if (dosage == "2")
                      buildTimeCard(
                        title: "Time 2",
                        time: time2,
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: time2 ?? TimeOfDay.now(),
                          );

                          if (picked != null) {
                            setStateDialog(
                              () {
                                time2 = picked;
                              },
                            );
                          }
                        },
                      ),
                    const SizedBox(height: 22),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );

                        if (picked != null) {
                          setStateDialog(
                            () {
                              expiry = picked;
                            },
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          color: Colors.grey.shade100,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              color: Colors.deepPurple,
                            ),
                            const SizedBox(width: 15),
                            Text(
                              expiry == null
                                  ? "Select Expiry Date"
                                  : DateFormat(
                                      'dd MMM yyyy',
                                    ).format(
                                      expiry!,
                                    ),
                              style: const TextStyle(
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () async {
                        final picked = await pickImageSheet();

                        if (picked != null) {
                          setStateDialog(
                            () {
                              image = picked;
                            },
                          );
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.withValues(
                            alpha: 0.08,
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.add_a_photo,
                              size: 38,
                              color: Colors.deepPurple,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Add Medicine Image",
                            ),
                            const SizedBox(height: 12),
                            if (image != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.file(
                                  image!,
                                  height: 120,
                                  width: 120,
                                  fit: BoxFit.cover,
                                ),
                              )
                            else if (data?["imagePath"] != null &&
                                data?["imagePath"] != "")
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.file(
                                  File(
                                    data!["imagePath"],
                                  ),
                                  height: 120,
                                  width: 120,
                                  fit: BoxFit.cover,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () async {
                          if (nameController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Enter medicine name",
                                ),
                              ),
                            );

                            return;
                          }

                          if (time1 == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Select Time 1",
                                ),
                              ),
                            );

                            return;
                          }

                          final medicineId = data?["medicineId"] ??
                              "MED_${DateTime.now().millisecondsSinceEpoch}";

                          final notification1 = DateTime.now()
                              .millisecondsSinceEpoch
                              .remainder(100000);

                          final notification2 = notification1 + 1;

                          final formatted1 = formatTime(
                            context,
                            time1!,
                          );

                          String formatted2 = "";

                          if (dosage == "2" && time2 != null) {
                            formatted2 = formatTime(
                              context,
                              time2!,
                            );
                          }

                          final medicineData = {
                            "medicineId": medicineId,
                            "name": nameController.text,
                            "stock": stockController.text,
                            "days": daysController.text,
                            "dosage": dosage,
                            "meal": meal,
                            "time1": formatted1,
                            "time1_hour": time1!.hour,
                            "time1_min": time1!.minute,
                            "time2": formatted2,
                            "time2_hour": dosage == "2" && time2 != null
                                ? time2!.hour
                                : null,
                            "time2_min": dosage == "2" && time2 != null
                                ? time2!.minute
                                : null,
                            "expiry": expiry != null
                                ? expiry.toString().split(" ")[0]
                                : "",
                            "imagePath":
                                image?.path ?? data?["imagePath"] ?? "",
                            "notificationIds": [
                              notification1,
                              notification2,
                            ],
                            "takenToday": false,
                            "missed": 0,
                            "completed": 0,
                            "takenMap": {},
                            "createdAt": Timestamp.now(),
                          };

                          if (doc == null) {
                            await FirebaseFirestore.instance
                                .collection("medicines")
                                .doc(medicineId)
                                .set(medicineData);
                          } else {
                            await FirebaseFirestore.instance
                                .collection("medicines")
                                .doc(doc.id)
                                .update(medicineData);
                          }

                          await NotificationService.scheduleNotification(
                            id: notification1,
                            hour: time1!.hour,
                            minute: time1!.minute,
                            medicineName: nameController.text,
                            medicineId: medicineId,
                            timeKey: "time1",
                          );

                          if (dosage == "2" && time2 != null) {
                            await NotificationService.scheduleNotification(
                              id: notification2,
                              hour: time2!.hour,
                              minute: time2!.minute,
                              medicineName: nameController.text,
                              medicineId: medicineId,
                              timeKey: "time2",
                            );
                          }

                          if (!mounted) {
                            return;
                          }

                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Medicine Saved ✅",
                              ),
                            ),
                          );
                        },
                        child: Text(
                          doc == null ? "Save Medicine" : "Update Medicine",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String formatTime(
    BuildContext context,
    TimeOfDay time,
  ) {
    final now = DateTime.now();

    final dt = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    return DateFormat(
      'hh:mm a',
    ).format(dt);
  }

  InputDecoration inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget buildField({
    required TextEditingController controller,
    required String hint,
    TextInputType type = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      decoration: inputDecoration().copyWith(
        hintText: hint,
      ),
    );
  }

  Widget buildTimeCard({
    required String title,
    required TimeOfDay? time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withValues(
                  alpha: 0.1,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.access_time,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    time == null
                        ? "Select Time"
                        : time.format(
                            context,
                          ),
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> deleteMedicine(
    String docId,
    List ids,
  ) async {
    await NotificationService.cancelNotifications(
      List<int>.from(ids),
    );

    await FirebaseFirestore.instance
        .collection("medicines")
        .doc(docId)
        .delete();
  }

  Widget medicineCard(
    QueryDocumentSnapshot doc,
  ) {
    final data = doc.data() as Map<String, dynamic>;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// IMAGE
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MedicineDetailScreen(
                    medicineId: doc.id,
                  ),
                ),
              );
            },
            child: Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: Colors.grey.shade200,
              ),
              child: data["imagePath"] != null && data["imagePath"] != ""
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.file(
                        File(data["imagePath"]),
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Icon(
                      Icons.medication,
                      size: 34,
                      color: Colors.deepPurple,
                    ),
            ),
          ),

          const SizedBox(width: 14),

          /// DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data["name"] ?? "",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data["meal"] ?? "",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 17,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        data["time2"] != null && data["time2"] != ""
                            ? "${data["time1"]}  •  ${data["time2"]}"
                            : data["time1"] ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          /// ACTION BUTTONS
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  openForm(doc: doc);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 20,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final confirm = await showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      title: const Text("Delete Medicine"),
                      content: const Text(
                        "Are you sure you want to delete this medicine?",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, false);
                          },
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                          child: const Text(
                            "Delete",
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    deleteMedicine(
                      doc.id,
                      data["notificationIds"] ?? [],
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.delete_rounded,
                    size: 20,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "Medicines",
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 10,
        onPressed: () {
          openForm();
        },
        icon: const Icon(
          Icons.add,
          color: Colors.white,
          size: 28,
        ),
        label: const Text(
          "Add Medicine",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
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

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No Medicines Added",
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              return medicineCard(
                docs[index],
              );
            },
          );
        },
      ),
    );
  }
}
