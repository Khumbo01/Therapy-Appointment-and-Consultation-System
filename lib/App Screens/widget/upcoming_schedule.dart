import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_provider.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_screen.dart';

class UpcomingSchedule extends StatelessWidget {
  const UpcomingSchedule({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("appointments")
          .where("status", isEqualTo: "booked")
          .where("userId", isEqualTo: user!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No upcoming appointments",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          );
        }

        final schedules = snapshot.data!.docs;

        return ListView.builder(
          itemCount: schedules.length,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final appointment = schedules[index].data() as Map<String, dynamic>;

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
                    // 🔹 Therapist info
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

                    // 🔹 Appointment Details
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

                    // 🔹 Upcoming Label + Chat button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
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
                                Icons.access_time,
                                color: Colors.blue,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                "Upcoming",
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final chatProvider = Provider.of<ChatProvider>(
                              context,
                              listen: false,
                            );

                            final doctorUid = appointment["therapistId"];
                            if (doctorUid == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Doctor UID missing"),
                                ),
                              );
                              return;
                            }

                            // Get or create chat room
                            final chatId =
                                await chatProvider.getChatRoom(doctorUid) ??
                                await chatProvider.createChatRoom(doctorUid);

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(
                                  chatId: chatId,
                                  receiverId: doctorUid,
                                  isTherapist: true, // ✅ add this line
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: const Text("Chat"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 14,
                            ),
                          ),
                        ),
                      ],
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
