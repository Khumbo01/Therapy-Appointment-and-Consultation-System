import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_provider.dart';
import 'package:flutter_firebase_project/App%20Screens/chat_screen.dart';

class UpcomingSchedule2 extends StatelessWidget {
  const UpcomingSchedule2({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text("You must be logged in to view appointments."),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("appointments")
          .where("therapistId", isEqualTo: user.uid)
          .where("status", isEqualTo: "booked")
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No upcoming appointments yet.",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          );
        }

        final appointments = snapshot.data!.docs;

        return ListView.builder(
          itemCount: appointments.length,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final appointment =
                appointments[index].data() as Map<String, dynamic>;

            final userId = appointment["userId"];

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection("users")
                  .doc(userId)
                  .get(),
              builder: (context, userSnapshot) {
                if (!userSnapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: LinearProgressIndicator(),
                  );
                }

                final clientData =
                    userSnapshot.data!.data() as Map<String, dynamic>?;

                final patientName = clientData?["name"] ?? "Unknown Client";
                final patientImage =
                    clientData?["profileImage"] ?? "images/Unknown_person.jpg";
                final appointmentDate = appointment["date"] ?? "Unknown Date";
                final appointmentTime = appointment["time"] ?? "Unknown Time";
                final paymentMethod = appointment["paymentMethod"] ?? "N/A";
                final amount = appointment["amount"] ?? "0";

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 👤 Patient info
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundImage: AssetImage(patientImage),
                              radius: 28,
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  patientName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  "Client",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // 📅 Appointment Details
                        Text(
                          "Date: $appointmentDate  •  Time: $appointmentTime",
                          style: const TextStyle(fontSize: 14),
                        ),
                        Text(
                          "Amount Paid: MWK $amount ($paymentMethod)",
                          style: const TextStyle(fontSize: 14),
                        ),

                        const SizedBox(height: 10),

                        // 🔹 Status + Chat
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

                                final clientId = appointment["userId"];
                                if (clientId == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Client information not available",
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                // Get or create chat room between therapist & client
                                final chatId =
                                    await chatProvider.getChatRoom(clientId) ??
                                    await chatProvider.createChatRoom(clientId);

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ChatScreen(
                                      chatId: chatId,
                                      receiverId: clientId,
                                      isTherapist: false,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.chat, size: 18),
                              label: const Text("Message"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade700,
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
      },
    );
  }
}
