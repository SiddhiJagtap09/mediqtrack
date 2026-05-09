import 'package:flutter/material.dart';

class MedicineActionScreen extends StatelessWidget {
  const MedicineActionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AlertDialog(
          title: const Text("Medicine Action"),
          content: const Text("Did you take your medicine?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Confirm"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Skip"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Later"),
            ),
          ],
        ),
      ),
    );
  }
}
