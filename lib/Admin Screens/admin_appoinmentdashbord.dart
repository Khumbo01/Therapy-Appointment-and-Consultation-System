// admin_appointment_dashboard.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Use this file as the admin appointments dashboard.
/// Requires packages:
///   cloud_firestore
///   firebase_auth
///   fl_chart

class AdminAppointmentDashboard extends StatefulWidget {
  const AdminAppointmentDashboard({super.key});

  @override
  State<AdminAppointmentDashboard> createState() =>
      _AdminAppointmentDashboardState();
}

class _AdminAppointmentDashboardState extends State<AdminAppointmentDashboard> {
  // Overview stats
  int totalAppointments = 0;
  int upcomingAppointments = 0;
  int completedAppointments = 0;
  int canceledAppointments = 0;

  // Recent appointments (top 2)
  List<Map<String, dynamic>> recentAppointments = [];

  // Bar chart data: counts per day for the selected range
  Map<String, int> countsPerDay = {}; // key: 'yyyy-MM-dd' -> count
  int selectedDays = 7;
  bool loadingChart = true;

  final firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      _fetchOverviewStats(),
      _fetchRecentAppointments(),
      _fetchCountsForDays(selectedDays),
    ]);
  }

  Future<void> _fetchOverviewStats() async {
    try {
      final snap = await firestore.collection('appointments').get();
      int total = snap.size;

      // Simple counts by status
      int upcoming = 0;
      int completed = 0;
      int canceled = 0;

      for (var doc in snap.docs) {
        final data = doc.data();
        final status = (data['status'] ?? '').toString().toLowerCase();
        if (status == 'booked' || status == 'upcoming') upcoming++;
        if (status == 'completed') completed++;
        if (status == 'canceled' || status == 'cancelled') canceled++;
      }

      setState(() {
        totalAppointments = total;
        upcomingAppointments = upcoming;
        completedAppointments = completed;
        canceledAppointments = canceled;
      });
    } catch (e) {
      debugPrint('fetchOverviewStats error: $e');
    }
  }

  Future<void> _fetchRecentAppointments() async {
    try {
      final snap = await firestore
          .collection('appointments')
          .orderBy('createdAt', descending: true)
          .limit(2)
          .get();
      final list = snap.docs.map((d) {
        final map = d.data();
        map['id'] = d.id;
        return map;
      }).toList();

      setState(() {
        recentAppointments = List<Map<String, dynamic>>.from(list);
      });
    } catch (e) {
      debugPrint('fetchRecentAppointments error: $e');
      setState(() => recentAppointments = []);
    }
  }

  Future<void> _fetchCountsForDays(int days) async {
    setState(() {
      loadingChart = true;
      countsPerDay = {};
    });

    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: days - 1)); // inclusive

    try {
      // Query appointments with createdAt >= start
      final snap = await firestore
          .collection('appointments')
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .get();

      final Map<String, int> tmpCounts = {};

      for (var doc in snap.docs) {
        final data = doc.data();
        final ts = data['createdAt'];
        DateTime dt;
        if (ts is Timestamp) {
          dt = ts.toDate();
        } else if (ts is DateTime) {
          dt = ts;
        } else {
          // fallback to now
          dt = DateTime.now();
        }
        final key = _formatDateKey(dt);
        tmpCounts[key] = (tmpCounts[key] ?? 0) + 1;
      }

      // ensure every day in range exists (even if zero)
      for (int i = 0; i < days; i++) {
        final day = start.add(Duration(days: i));
        final key = _formatDateKey(day);
        tmpCounts.putIfAbsent(key, () => 0);
      }

      // sort by date
      final sorted = Map.fromEntries(
        tmpCounts.entries.toList()..sort(
          (a, b) => DateTime.parse(a.key).compareTo(DateTime.parse(b.key)),
        ),
      );

      setState(() {
        countsPerDay = sorted.map((k, v) => MapEntry(k, v));
        loadingChart = false;
      });
    } catch (e) {
      debugPrint('fetchCountsForDays error: $e');
      setState(() {
        loadingChart = false;
        countsPerDay = {};
      });
    }
  }

  String _formatDateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _shortLabel(String key) {
    final dt = DateTime.parse(key);
    // show "dd MMM" for compact label
    final monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${monthNames[dt.month - 1]}';
  }

  Future<void> _onDaysSelected(int days) async {
    setState(() {
      selectedDays = days;
    });
    await _fetchCountsForDays(days);
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      // adjust to your login route
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const SizedBox()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
          'Appointments Dashboard',
          style: TextStyle(
            color: Colors.blue.shade700,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshAll,
            tooltip: 'Refresh',
            color: Colors.blueGrey,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Appointment Overview Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Appointment Overview',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  // small legend or filter
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.blueGrey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Last $selectedDays days',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // four small cards (Grid)
              GridView.count(
                crossAxisCount: isWide ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.4,
                children: [
                  _smallStatCard(
                    icon: Icons.calendar_month,
                    label: 'Total',
                    value: totalAppointments.toString(),
                    color: Colors.blueAccent,
                  ),
                  _smallStatCard(
                    icon: Icons.schedule,
                    label: 'Upcoming',
                    value: upcomingAppointments.toString(),
                    color: Colors.orangeAccent,
                  ),
                  _smallStatCard(
                    icon: Icons.check_circle,
                    label: 'Completed',
                    value: completedAppointments.toString(),
                    color: Colors.green,
                  ),
                  _smallStatCard(
                    icon: Icons.cancel,
                    label: 'Cancelled',
                    value: canceledAppointments.toString(),
                    color: Colors.redAccent,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Recent appointments + view all
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Appointments',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AllAppointmentsPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.list_alt),
                    label: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _recentAppointmentsList(),

              const SizedBox(height: 18),

              // Bar chart controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Appointments (by day)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  DropdownButton<int>(
                    value: selectedDays,
                    items: const [
                      DropdownMenuItem(value: 7, child: Text('7 days')),
                      DropdownMenuItem(value: 14, child: Text('14 days')),
                      DropdownMenuItem(value: 30, child: Text('30 days')),
                      DropdownMenuItem(value: 90, child: Text('90 days')),
                    ],
                    onChanged: (v) {
                      if (v != null) _onDaysSelected(v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Chart container
              Container(
                height: 260,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: loadingChart
                    ? const Center(child: CircularProgressIndicator())
                    : countsPerDay.isEmpty
                    ? const Center(child: Text('No data for selected period'))
                    : _buildBarChart(),
              ),

              const SizedBox(height: 18),
              // small footer note
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Data is sourced from appointments collection (createdAt timestamp).',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -- widgets --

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
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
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

  Widget _recentAppointmentsList() {
    if (recentAppointments.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text('No recent appointments.'),
      );
    }

    return Column(
      children: recentAppointments.map((d) {
        final doctorName = d['doctorName'] ?? 'Unknown';
        final date = d['date'] ?? '';
        final time = d['time'] ?? '';
        final amount = d['amount'] ?? 0;
        final status = d['status'] ?? '';

        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              radius: 26,
              backgroundImage: AssetImage(
                d['profileImage'] ?? 'images/doctor1.jpg',
              ),
              backgroundColor: Colors.grey[200],
            ),
            title: Text(
              doctorName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('$date • $time'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'MWK $amount',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 4),
                Text(status.toString(), style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBarChart() {
    final keys = countsPerDay.keys.toList();
    final values = countsPerDay.values.toList();
    final maxVal = values.isEmpty
        ? 1
        : (values.reduce((a, b) => a > b ? a : b));
    final spots = <BarChartGroupData>[];

    for (int i = 0; i < keys.length; i++) {
      final v = values[i].toDouble();
      spots.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: v,
              width: keys.length > 20 ? 6 : 10,
              borderRadius: BorderRadius.circular(6),
              color: Colors.blueAccent,
              rodStackItems: [],
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceBetween,
        maxY: (maxVal + 1).toDouble(),
        gridData: FlGridData(show: true),
        // replace your FlTitlesData(...) block with this
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              // interval kept as 1 so each bar gets a label
              interval: 1,
              reservedSize: 48,
              getTitlesWidget: (double value, TitleMeta meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= keys.length)
                  return const SizedBox.shrink();

                final label = _shortLabel(keys[idx]);
                // rotate labels when many bars to avoid overlap
                final shouldRotate = keys.length > 8;
                final labelWidget = Text(
                  label,
                  style: const TextStyle(fontSize: 10),
                );

                final child = shouldRotate
                    ? Transform.rotate(
                        angle: -0.6,
                        child: labelWidget,
                      ) // -0.6 rad ≈ -34°
                    : labelWidget;

                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 6,
                  child: child,
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: 1,
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),

        borderData: FlBorderData(show: false),
        barGroups: spots,
      ),
      swapAnimationDuration: const Duration(milliseconds: 400),
    );
  }
}

/// A simple all-appointments page (opens when "View All" pressed)
class AllAppointmentsPage extends StatelessWidget {
  const AllAppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Appointments'),
        backgroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No appointments found.'));
          }

          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, idx) {
              final d = docs[idx].data() as Map<String, dynamic>;
              final doctorName = d['doctorName'] ?? 'Unknown';
              final date = d['date'] ?? '';
              final time = d['time'] ?? '';
              final amount = d['amount'] ?? 0;
              final status = d['status'] ?? '';
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: AssetImage(
                      d['profileImage'] ?? 'images/doctor1.jpg',
                    ),
                  ),
                  title: Text(
                    doctorName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('$date • $time'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'MWK $amount',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        status.toString(),
                        style: const TextStyle(fontSize: 12),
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
