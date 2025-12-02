import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App Screens/edittherapistprofilescreen.dart';
import 'package:flutter_firebase_project/App Screens/therapist_scedule_screen.dart';

class TherapistHomeScreen extends StatefulWidget {
  final Function(int) onTabSelected;
  const TherapistHomeScreen({super.key, required this.onTabSelected});

  @override
  State<TherapistHomeScreen> createState() => _TherapistHomeScreenState();
}

class _TherapistHomeScreenState extends State<TherapistHomeScreen> {
  String therapistName = "";
  String profileImage = "";

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  int availableSlots = 0;
  int bookedSlots = 0;
  int completedSlots = 0;
  bool loading = true;
  bool hasNotifications = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
    _checkNotifications();
  }

  Future<void> _loadStats() async {
    setState(() => loading = true);

    final user = auth.currentUser;
    if (user == null) return;

    try {
      // Get therapist profile
      final doc = await firestore.collection('therapists').doc(user.uid).get();

      if (doc.exists) {
        therapistName = doc.data()?['name'] ?? "Therapist";
        profileImage = doc.data()?['profileImage'] ?? "";
      }
      final availability = await firestore
          .collection('therapists')
          .doc(user.uid)
          .collection('availability')
          .where('status', isEqualTo: 'available')
          .where('archived', isEqualTo: false)
          .get();

      final booked = await firestore
          .collection('appointments')
          .where('therapistId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'booked')
          .get();

      final completed = await firestore
          .collection('appointments')
          .where('therapistId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'completed')
          .get();

      setState(() {
        availableSlots = availability.size;
        bookedSlots = booked.size;
        completedSlots = completed.size;
        loading = false;
      });
    } catch (e) {
      debugPrint("Error loading stats: $e");
      setState(() => loading = false);
    }
  }

  Future<void> _checkNotifications() async {
    final user = auth.currentUser;
    if (user == null) return;

    final snap = await firestore
        .collection('notifications')
        .where('therapistId', isEqualTo: user.uid)
        .where('isRead', isEqualTo: false)
        .get();

    setState(() => hasNotifications = snap.docs.isNotEmpty);
  }

  void _showNotifications() async {
    final user = auth.currentUser;
    if (user == null) return;

    final snap = await firestore
        .collection('notifications')
        .where('therapistId', isEqualTo: user.uid)
        .get();

    if (snap.docs.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No new notifications")));
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text("Notifications"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: snap.docs.map((d) {
              final data = d.data();
              return ListTile(
                leading: const Icon(Icons.notifications, color: Colors.blue),
                title: Text(data['message'] ?? ''),
                subtitle: Text(
                  (data['timestamp'] as Timestamp)
                      .toDate()
                      .toString()
                      .substring(0, 16),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              for (var doc in snap.docs) {
                doc.reference.update({'isRead': true});
              }
              Navigator.pop(context);
              setState(() => hasNotifications = false);
            },
            child: const Text("Mark all as read"),
          ),
        ],
      ),
    );
  }

  Widget _smallStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withOpacity(0.12),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("No therapist logged in")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 2,
        title: const Text(
          "Therapist Dashboard",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: profileImage.isNotEmpty
                          ? AssetImage(profileImage)
                          : null,
                      child: profileImage.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 32,
                              color: Colors.grey,
                            )
                          : null,
                    ),

                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Welcome, $therapistName",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// OVERVIEW
              const Text(
                "Your Overview",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.4,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                children: [
                  _smallStatCard(
                    icon: Icons.calendar_month,
                    label: "Available",
                    value: loading ? "..." : "$availableSlots",
                    color: Colors.green,
                  ),
                  _smallStatCard(
                    icon: Icons.event,
                    label: "Booked",
                    value: loading ? "..." : "$bookedSlots",
                    color: Colors.blue,
                  ),
                  _smallStatCard(
                    icon: Icons.check_circle,
                    label: "Completed",
                    value: loading ? "..." : "$completedSlots",
                    color: Colors.orange,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// QUICK ACTIONS
              const Text(
                "Quick Actions",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              Column(
                children: [
                  _actionCard(
                    icon: Icons.person,
                    title: "Edit Profile",
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditTherapistProfileScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _actionCard(
                    icon: Icons.chat_bubble,
                    title: "Therapy Sessions",
                    color: Colors.green,
                    onTap: () => widget.onTabSelected(1),
                  ),
                  const SizedBox(height: 12),

                  _actionCard(
                    icon: Icons.schedule,
                    title: "Set Availability",
                    color: Colors.redAccent,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TherapistScheduleScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _actionCard(
                    icon: Icons.list_alt,
                    title: "Manage Appointments",
                    color: Colors.blueAccent,
                    onTap: () => widget.onTabSelected(2),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// RECENT ACTIVITY
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  title: const Text(
                    "Recent Activity",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "$bookedSlots upcoming • $completedSlots completed",
                  ),
                  trailing: const Icon(Icons.trending_up, color: Colors.blue),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
