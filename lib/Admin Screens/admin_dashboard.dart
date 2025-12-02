// lib/admin_home_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/Admin%20Screens/admin_appoinmentdashbord.dart';
import 'package:flutter_firebase_project/Admin%20Screens/admin_transactions_dashboard.dart';
import 'package:flutter_firebase_project/Admin%20Screens/usermanage.dart';
import 'package:flutter_firebase_project/Login%20Signup/Screen/login.dart';

class AdminHomeScreen extends StatefulWidget {
  final Function(int) onTabSelected;
  const AdminHomeScreen({super.key, required this.onTabSelected});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  // Stats
  int totalUsers = 0;
  int totalTherapists = 0;
  int totalTransactions = 0;
  double totalRevenue = 0.0;

  bool loading = true;

  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _loadAllStats();
  }

  Future<void> _loadAllStats() async {
    setState(() => loading = true);

    try {
      // Parallel fetch
      final results = await Future.wait([
        firestore.collection('users').get(),
        firestore.collection('therapists').get(),
        firestore.collection('transactions').get(),
      ]);

      final QuerySnapshot usersSnap = results[0] as QuerySnapshot;
      final QuerySnapshot therapistsSnap = results[1] as QuerySnapshot;
      final QuerySnapshot txSnap = results[2] as QuerySnapshot;

      double revenue = 0.0;
      for (final doc in txSnap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        // Accept number or string amount
        final amt = data['amount'];
        if (amt != null) {
          final parsed =
              double.tryParse(amt.toString()) ??
              (amt is num ? amt.toDouble() : 0.0);
          // consider only successful transactions for revenue
          final status = (data['status'] ?? '').toString().toLowerCase();
          if (status == 'success') revenue += parsed;
        }
      }

      if (mounted) {
        setState(() {
          totalUsers = usersSnap.size;
          totalTherapists = therapistsSnap.size;
          totalTransactions = txSnap.size;
          totalRevenue = revenue;
          loading = false;
        });
      }
    } catch (e, st) {
      debugPrint('Error loading stats: $e\n$st');
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _logout() async {
    await auth.signOut();
    if (!mounted) return;
    // Replace with your login route
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  // Replace these with your real pages
  void _openManageUsers() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Usermanage()));
  }

  void _openManageTherapists() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdminAppointmentDashboard()),
    );
  }

  void _openManageTransactions() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdminTransactionsDashboard()),
    );
  }

  String _adminDisplayName() {
    final user = auth.currentUser;
    if (user == null) return 'Admin';
    final name = user.displayName;
    if (name != null && name.trim().isNotEmpty) return name;
    final email = user.email;
    return email != null ? email.split('@').first : 'Admin';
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 6),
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
          ),
        ],
      ),
    );
  }

  Widget _bigNavCard({
    required String title,
    required IconData icon,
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
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        title: Text(
          'Admin Home',
          style: TextStyle(
            color: Colors.blue.shade700,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadAllStats,
            icon: const Icon(Icons.refresh),
            color: Colors.blueGrey,
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            color: Colors.redAccent,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAllStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                margin: const EdgeInsets.only(bottom: 14),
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
                      backgroundImage: auth.currentUser?.photoURL != null
                          ? NetworkImage(auth.currentUser!.photoURL!)
                                as ImageProvider
                          : const AssetImage('images/Unknown_person.jpg'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, ${_adminDisplayName()}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Stats header
              const Text(
                'Platform Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // small stats grid
              GridView.count(
                crossAxisCount: isWide ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.4,
                children: [
                  _smallStatCard(
                    icon: Icons.people,
                    label: 'Users',
                    value: loading ? '...' : totalUsers.toString(),
                    color: Colors.blueAccent,
                  ),
                  _smallStatCard(
                    icon: Icons.health_and_safety,
                    label: 'Therapists',
                    value: loading ? '...' : totalTherapists.toString(),
                    color: Colors.green,
                  ),
                  _smallStatCard(
                    icon: Icons.receipt_long,
                    label: 'Transactions',
                    value: loading ? '...' : totalTransactions.toString(),
                    color: Colors.deepPurple,
                  ),
                  _smallStatCard(
                    icon: Icons.monetization_on,
                    label: 'Revenue',
                    value: loading
                        ? '...'
                        : 'MWK ${totalRevenue.toStringAsFixed(0)}',
                    color: Colors.orange,
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Navigation buttons
              const Text(
                'Quick Actions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: isWide ? 2 : 1,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: isWide ? 3.4 : 3,
                children: [
                  _bigNavCard(
                    title: 'Manage Users',
                    icon: Icons.people,
                    color: Colors.blue,
                    onTap: () => widget.onTabSelected(3),
                  ),
                  _bigNavCard(
                    title: 'Manage Appointments',
                    icon: Icons.calendar_month,
                    color: Colors.green,
                    onTap: () => widget.onTabSelected(1),
                  ),
                  _bigNavCard(
                    title: 'Manage Transactions',
                    icon: Icons.receipt_long,
                    color: Colors.deepPurple,
                    onTap: () => widget.onTabSelected(2),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // small footer
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pull down to refresh • Data from Firestore collections: users, therapists, transactions.',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
