import 'package:flutter/material.dart';
import 'doctor_screen.dart';

class HospitalScreen extends StatelessWidget {
  const HospitalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hospitals = [
      "City Hospital",
      "Apollo Clinic",
      "Sunrise Medical Center",
      "Care Hospital",
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Hospitals")),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: hospitals.length,
        itemBuilder: (context, index) {
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.local_hospital,
                color: Color(0xFF6A0DAD),
              ),
              title: Text(hospitals[index]),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        DoctorScreen(hospitalName: hospitals[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
