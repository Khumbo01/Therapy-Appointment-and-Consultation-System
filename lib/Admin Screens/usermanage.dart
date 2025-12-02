import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/ManageUsersPage.dart';
import 'package:flutter_firebase_project/admin_signup.dart';
import 'package:flutter_firebase_project/therapist_signup.dart';

class Usermanage extends StatefulWidget {
  const Usermanage({super.key});

  @override
  State<Usermanage> createState() => _UsermanageState();
}

class _UsermanageState extends State<Usermanage> {
  Future<Map<String, int>> fetchStats() async {
    final users = await FirebaseFirestore.instance.collection("users").get();
    final therapists = await FirebaseFirestore.instance
        .collection("therapists")
        .get();
    final admins = await FirebaseFirestore.instance.collection("admins").get();

    return {
      "users": users.size,
      "therapists": therapists.size,
      "admins": admins.size,
    };
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 3,
        centerTitle: true,
        title: Text(
          'User Management Dashboard',
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w700),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Page Title
            const Text(
              "Manage Platform Users",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            /// GRID BUTTONS
            GridView.count(
              crossAxisCount: isWide ? 3 : 1,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: isWide ? 2.8 : 3,
              children: [
                _menuCard(
                  title: "Manage Users",
                  icon: Icons.people,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const Manageuserspage(),
                      ),
                    );
                  },
                ),
                _menuCard(
                  title: "Manage Therapists",
                  icon: Icons.health_and_safety,
                  color: Colors.green,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TherapistSignUpScreen(),
                      ),
                    );
                  },
                ),
                _menuCard(
                  title: "Manage Admins",
                  icon: Icons.admin_panel_settings,
                  color: Colors.deepPurple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminSignUpScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 28),

            /// 🔵 LIVE STATS SECTION
            const Text(
              "Platform Statistics",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            FutureBuilder<Map<String, int>>(
              future: fetchStats(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final stats = snapshot.data!;

                return GridView.count(
                  crossAxisCount: isWide ? 3 : 1,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.6,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    _statsCard("Total Users", stats["users"]!, Colors.blue),
                    _statsCard(
                      "Total Therapists",
                      stats["therapists"]!,
                      Colors.green,
                    ),
                    _statsCard(
                      "Total Admins",
                      stats["admins"]!,
                      Colors.deepPurple,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 30),

            /// 📊 CHARTS SECTION
            const Text(
              "User Visual Analytics",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            _chartSection(),
          ],
        ),
      ),
    );
  }

  /// ---------------------
  /// MENU CARD UI
  /// ---------------------
  Widget _menuCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 7,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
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
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ---------------------
  /// STATS CARD UI
  /// ---------------------
  Widget _statsCard(String title, int value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withOpacity(0.12),
            child: Icon(Icons.bar_chart, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "$value",
                style: TextStyle(
                  fontSize: 22,
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// ---------------------
  /// CHART UI
  /// ---------------------
  Widget _chartSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "User Distribution",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 200),

          /// Pie Chart
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    color: Colors.blue,
                    value: 60,
                    title: "Users",
                    radius: 55,
                  ),
                  PieChartSectionData(
                    color: Colors.green,
                    value: 25,
                    title: "Therapists",
                    radius: 55,
                  ),
                  PieChartSectionData(
                    color: Colors.deepPurple,
                    value: 15,
                    title: "Admins",
                    radius: 55,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),
          const Text(
            "Monthly Signups",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                barGroups: [
                  BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 40)]),
                  BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 60)]),
                  BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 25)]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
