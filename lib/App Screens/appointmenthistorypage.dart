import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AppointmentHistoryPage extends StatelessWidget {
  const AppointmentHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Appointment History"),
        backgroundColor: Colors.blueAccent,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("appointments")
            .orderBy("createdAt", descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No appointments yet.",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final appointments = snapshot.data!.docs;

          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final data = appointments[index].data() as Map<String, dynamic>;

              // Detect image type (local asset vs Firebase URL)
              ImageProvider imageProvider = const AssetImage(
                "assets/images/default_doctor.png",
              );

              if (data["profileImage"] != null &&
                  data["profileImage"].toString().isNotEmpty) {
                final img = data["profileImage"].toString();

                if (img.startsWith("http")) {
                  imageProvider = NetworkImage(img);
                } else {
                  imageProvider = AssetImage(img);
                }
              }

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: AssetImage(
                      data['profileImage'] ?? 'images/doctor1.jpg',
                    ),
                  ),
                  title: Text(data['doctorName'] ?? "Unknown"),
                  subtitle: Text("${data['date']} • ${data['time']}"),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        data['status'] ?? 'N/A',
                        style: TextStyle(
                          color: data['status'] == 'completed'
                              ? Colors.green
                              : Colors.orangeAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "MWK ${data['amount'] ?? 0}",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
