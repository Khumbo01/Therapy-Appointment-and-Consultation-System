import 'package:flutter/material.dart';

class TherapistProfileScreen extends StatelessWidget {
  final String name;
  final String specialty;
  final String imagePath;
  final String fee;
  final String location;

  TherapistProfileScreen({
    required this.name,
    required this.specialty,
    required this.imagePath,
    required this.fee,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundImage: AssetImage(imagePath),
              ),
            ),
            SizedBox(height: 20),
            Text("Specialty: $specialty"),
            Text("Fee: $fee"),
            Text("Location: $location"),
          ],
        ),
      ),
    );
  }
}
