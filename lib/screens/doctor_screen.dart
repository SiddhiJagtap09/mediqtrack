import 'package:flutter/material.dart';
import 'slot_screen.dart';

class DoctorScreen extends StatelessWidget {
  final String hospitalName;

  const DoctorScreen({
    super.key,
    required this.hospitalName,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> doctors = [
      {
        "name": "Dr. Sharma",
        "specialist": "General Physician",
        "experience": "12 Years Experience",
        "icon": Icons.medical_services_rounded,
        "color": Colors.deepPurple,
      },
      {
        "name": "Dr. Mehta",
        "specialist": "Cardiologist",
        "experience": "10 Years Experience",
        "icon": Icons.favorite_rounded,
        "color": Colors.red,
      },
      {
        "name": "Dr. Patel",
        "specialist": "Dermatologist",
        "experience": "8 Years Experience",
        "icon": Icons.face_retouching_natural_rounded,
        "color": Colors.orange,
      },
      {
        "name": "Dr. Khan",
        "specialist": "Orthopedic",
        "experience": "15 Years Experience",
        "icon": Icons.accessibility_new_rounded,
        "color": Colors.green,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xfff6f4fb),

      appBar: AppBar(
        backgroundColor: const Color(0xfff6f4fb),
        elevation: 0,
        centerTitle: true,
        title: Text(
          hospitalName,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Available Doctors",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "Choose your doctor for consultation",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 24),

            Expanded(
              child: ListView.builder(
                itemCount: doctors.length,
                itemBuilder: (context, index) {
                  final doctor = doctors[index];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SlotScreen(
                            doctorName:
                                "${doctor["name"]} (${doctor["specialist"]})",
                            hospitalName: hospitalName,
                          ),
                        ),
                      );
                    },

                    child: Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),

                      child: Row(
                        children: [
                          Container(
                            width: 75,
                            height: 75,
                            decoration: BoxDecoration(
                              color: doctor["color"]
                                  .withOpacity(0.12),
                              borderRadius:
                                  BorderRadius.circular(22),
                            ),
                            child: Icon(
                              doctor["icon"],
                              color: doctor["color"],
                              size: 38,
                            ),
                          ),

                          const SizedBox(width: 18),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doctor["name"],
                                  maxLines: 1,
                                  overflow:
                                      TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: doctor["color"]
                                        .withOpacity(0.1),
                                    borderRadius:
                                        BorderRadius.circular(
                                      14,
                                    ),
                                  ),
                                  child: Text(
                                    doctor["specialist"],
                                    style: TextStyle(
                                      fontSize: 13,
                                      color:
                                          doctor["color"],
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Row(
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      color: Colors.orange,
                                      size: 18,
                                    ),

                                    const SizedBox(width: 5),

                                    Text(
                                      doctor["experience"],
                                      style: TextStyle(
                                        color:
                                            Colors.grey.shade700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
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