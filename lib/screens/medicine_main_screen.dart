import 'package:flutter/material.dart';
import 'package:mediqtrack/screens/medicine_screen.dart';
import 'package:mediqtrack/screens/progress_screen.dart';
import 'package:mediqtrack/screens/today_screen.dart';

class MedicineMainScreen extends StatefulWidget {
  const MedicineMainScreen({super.key});

  @override
  State<MedicineMainScreen> createState() => _MedicineMainScreenState();
}

class _MedicineMainScreenState extends State<MedicineMainScreen> {
  int currentIndex = 0;

  final List<Widget> screens = [
    const TodayScreen(),
    const ProgressScreen(),
    const MedicineScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        backgroundColor: Colors.white,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: "Today",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Progress",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication),
            label: "Medicine",
          ),
        ],
      ),
    );
  }
}
