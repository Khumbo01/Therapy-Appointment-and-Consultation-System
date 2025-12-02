import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Screens/demopayscreen.dart';

class DoctorDetailPage extends StatelessWidget {
  final Map<String, dynamic> doctor;
  const DoctorDetailPage({Key? key, required this.doctor}) : super(key: key);

  Stream<DocumentSnapshot> getTherapist(String uid) {
    return FirebaseFirestore.instance
        .collection("therapists")
        .doc(uid)
        .snapshots();
  }

  Stream<QuerySnapshot> getAvailability(String uid) {
    return FirebaseFirestore.instance
        .collection("therapists")
        .doc(uid)
        .collection("availability")
        .where("status", isEqualTo: "available")
        .where("archived", isEqualTo: false)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final String uid = doctor["uid"];

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text(
          "Therapist Details",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
        elevation: 3,
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: getTherapist(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Therapist not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 Profile Header Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.grey[200],
                        backgroundImage:
                            data["profileImage"] != null &&
                                data["profileImage"].toString().isNotEmpty
                            ? (data["profileImage"].toString().startsWith(
                                    "http",
                                  )
                                  ? NetworkImage(data["profileImage"])
                                  : AssetImage(data["profileImage"])
                                        as ImageProvider)
                            : const AssetImage(
                                "assets/images/default_doctor.png",
                              ),
                      ),

                      const SizedBox(height: 12),
                      Text(
                        data["name"] ?? "Unknown Therapist",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data["specialty"] ?? "Specialty not available",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.blue.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data["qualification"] ?? "",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // 🔹 Info sections
                _infoCard("Bio", data["bio"] ?? "No bio available."),
                _infoCard(
                  "Experience",
                  data["experience"] ?? "No experience available.",
                ),
                _infoCard(
                  "Languages",
                  data["languages"] ?? "No language information.",
                ),
                _infoCard("Fee", "MWK ${data["fee"] ?? '15,000'}"),

                const SizedBox(height: 25),

                const Text(
                  "Available Slots",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                // 🔹 StreamBuilder for slots
                StreamBuilder<QuerySnapshot>(
                  stream: getAvailability(uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Text(
                          "No available slots at the moment.",
                          style: TextStyle(
                            color: Colors.black54,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      );
                    }

                    final slots = snapshot.data!.docs;

                    return Column(
                      children: slots.map((slot) {
                        final slotData = slot.data() as Map<String, dynamic>;

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          elevation: 3,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            leading: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.all(8),
                              child: const Icon(
                                Icons.schedule,
                                color: Colors.blue,
                              ),
                            ),
                            title: Text(
                              "${slotData["date"] ?? "N/A"}  •  ${slotData["time"] ?? ""}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            subtitle: const Text(
                              "Status: Available",
                              style: TextStyle(color: Colors.green),
                            ),
                            trailing: ElevatedButton(
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection("therapists")
                                    .doc(uid)
                                    .collection("availability")
                                    .doc(slot.id)
                                    .update({"status": "pending_payment"});

                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (_) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );

                                await Future.delayed(
                                  const Duration(milliseconds: 400),
                                );

                                if (context.mounted) {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DemoPaymentScreen(
                                        doctor: doctor,
                                        slotId: slot.id,
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade700,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                "Book",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🔹 Reusable info card widget
  Widget _infoCard(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
