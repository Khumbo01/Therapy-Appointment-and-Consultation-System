import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TherapistScheduleScreen extends StatefulWidget {
  const TherapistScheduleScreen({super.key});

  @override
  State<TherapistScheduleScreen> createState() =>
      _TherapistScheduleScreenState();
}

class _TherapistScheduleScreenState extends State<TherapistScheduleScreen> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  String filterType = "active"; // active | completed | all

  final user = FirebaseAuth.instance.currentUser;

  Stream<QuerySnapshot> getSlots() {
    if (user == null) return const Stream.empty();

    final collection = FirebaseFirestore.instance
        .collection("therapists")
        .doc(user!.uid)
        .collection("availability");

    if (filterType == "active") {
      return collection.where("archived", isEqualTo: false).snapshots();
    } else if (filterType == "completed") {
      return collection.where("status", isEqualTo: "completed").snapshots();
    } else {
      return collection.snapshots();
    }
  }

  Future<void> pickDateTime() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: Colors.blue.shade700,
            onPrimary: Colors.white,
            onSurface: Colors.black87,
          ),
        ),
        child: child!,
      ),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: Colors.blue.shade700,
            onPrimary: Colors.white,
            onSurface: Colors.black87,
          ),
        ),
        child: child!,
      ),
    );

    if (time == null) return;

    setState(() {
      selectedDate = date;
      selectedTime = time;
    });
  }

  Future<void> addAvailabilitySlot() async {
    if (selectedDate != null && selectedTime != null && user != null) {
      final fullDateTime = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        selectedTime!.hour,
        selectedTime!.minute,
      );

      await FirebaseFirestore.instance
          .collection("therapists")
          .doc(user!.uid)
          .collection("availability")
          .add({
            "date": DateFormat("dd/MM/yyyy").format(selectedDate!),
            "time": selectedTime!.format(context),
            "status": "available",
            "archived": false,
            "timestamp": fullDateTime,
          });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Time slot added successfully ✅")),
      );

      setState(() {
        selectedDate = null;
        selectedTime = null;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please pick a date and time")),
      );
    }
  }

  Future<void> archiveSlot(String slotId) async {
    if (user != null) {
      await FirebaseFirestore.instance
          .collection("therapists")
          .doc(user!.uid)
          .collection("availability")
          .doc(slotId)
          .update({"archived": true});
    }
  }

  Future<void> markSlotCompleted(String slotId) async {
    if (user == null) return;

    final firestore = FirebaseFirestore.instance;
    final therapistRef = firestore.collection("therapists").doc(user!.uid);

    try {
      // 1️⃣ Mark slot as completed
      await therapistRef.collection("availability").doc(slotId).update({
        "status": "completed",
        "archived": true,
      });

      // 2️⃣ Check if an appointment exists for this slot
      final appointmentQuery = await firestore
          .collection("appointments")
          .where("slotId", isEqualTo: slotId)
          .where("therapistId", isEqualTo: user!.uid)
          .get();

      if (appointmentQuery.docs.isNotEmpty) {
        // 3️⃣ Update all related appointments
        for (var doc in appointmentQuery.docs) {
          await firestore.collection("appointments").doc(doc.id).update({
            "status": "completed",
          });
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Slot & appointment marked completed ✅"),
          ),
        );
      } else {
        // 4️⃣ If no appointment exists
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Slot marked completed — no bookings found"),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error updating: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "My Availability",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Add new slot card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Add New Availability",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      selectedDate == null || selectedTime == null
                          ? "No date/time selected"
                          : "Selected: ${DateFormat("dd MMM yyyy").format(selectedDate!)} at ${selectedTime!.format(context)}",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.calendar_today),
                            label: const Text("Pick Date & Time"),
                            onPressed: pickDateTime,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: addAvailabilitySlot,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                          ),
                          child: const Text("Add"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Filter Dropdown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "My Slots",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                DropdownButton<String>(
                  value: filterType,
                  dropdownColor: Colors.white,
                  style: const TextStyle(color: Colors.black),
                  underline: const SizedBox(),
                  onChanged: (value) {
                    setState(() {
                      filterType = value!;
                    });
                  },
                  items: const [
                    DropdownMenuItem(
                      value: "active",
                      child: Text("Active Slots"),
                    ),
                    DropdownMenuItem(
                      value: "completed",
                      child: Text("Completed Slots"),
                    ),
                    DropdownMenuItem(value: "all", child: Text("All Slots")),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Slots List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: getSlots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No slots found."));
                  }

                  final slots = snapshot.data!.docs;

                  return ListView(
                    children: slots.map((slot) {
                      final data = slot.data() as Map<String, dynamic>;
                      final slotId = slot.id;

                      Color statusColor;
                      if (data["status"] == "completed") {
                        statusColor = Colors.green;
                      } else if (data["status"] == "booked") {
                        statusColor = Colors.orange;
                      } else {
                        statusColor = Colors.blue;
                      }

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Icon(Icons.schedule, color: statusColor),
                          title: Text("${data["date"]} • ${data["time"]}"),
                          subtitle: Text("Status: ${data["status"]}"),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              if (data["status"] == "available")
                                IconButton(
                                  icon: const Icon(
                                    Icons.archive,
                                    color: Colors.orange,
                                  ),
                                  tooltip: "Archive slot",
                                  onPressed: () => archiveSlot(slotId),
                                ),
                              if (data["status"] == "booked")
                                IconButton(
                                  icon: const Icon(
                                    Icons.done_all,
                                    color: Colors.green,
                                  ),
                                  tooltip: "Mark completed",
                                  onPressed: () => markSlotCompleted(slotId),
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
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
