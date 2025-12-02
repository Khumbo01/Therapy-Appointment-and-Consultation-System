import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CompletedAppointmentsPage extends StatelessWidget {
  const CompletedAppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("appointments")
          .where("status", isEqualTo: "completed")
          .where("userId", isEqualTo: user!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No completed appointments yet",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          );
        }

        final completedAppointments = snapshot.data!.docs;

        return ListView.builder(
          itemCount: completedAppointments.length,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final appointment =
                completedAppointments[index].data() as Map<String, dynamic>;

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Therapist info row
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundImage: AssetImage(
                            appointment["profileImage"] ?? "assets/doctor1.jpg",
                          ),
                          radius: 28,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appointment["doctorName"] ?? "Therapist",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              appointment["specialty"] ?? "Therapy Specialist",
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Appointment Details
                    Text(
                      "Date: ${appointment["date"]}  •  Time: ${appointment["time"]}",
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      "Transaction ID: ${appointment["txnId"]}",
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      "Amount Paid: MWK ${appointment["amount"]} (${appointment["paymentMethod"]})",
                      style: const TextStyle(fontSize: 14),
                    ),

                    const SizedBox(height: 10),

                    // Completed Label
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 10,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            "Completed",
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
