// admin_transactions_dashboard.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AdminTransactionsDashboard extends StatefulWidget {
  const AdminTransactionsDashboard({super.key});

  @override
  State<AdminTransactionsDashboard> createState() =>
      _AdminTransactionsDashboardState();
}

class _AdminTransactionsDashboardState
    extends State<AdminTransactionsDashboard> {
  // Overview stats
  int totalTxns = 0;
  int successTxns = 0;
  int failedTxns = 0;
  double totalRevenue = 0.0;

  // Recent 2 transactions
  List<Map<String, dynamic>> recentTxns = [];

  // Chart data (counts per day)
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
      _fetchRecentTransactions(),
      _fetchCountsForDays(selectedDays),
    ]);
  }

  Future<void> _fetchOverviewStats() async {
    try {
      final snap = await firestore.collection('transactions').get();

      int total = snap.size;
      int success = 0;
      int failed = 0;
      double revenue = 0.0;

      for (var doc in snap.docs) {
        final data = doc.data();
        final status = (data['status'] ?? '').toString();
        final amt = double.tryParse(data['amount']?.toString() ?? '') ?? 0.0;

        if (status.toLowerCase() == 'success') {
          success++;
          revenue += amt;
        } else {
          failed++;
        }
      }

      setState(() {
        totalTxns = total;
        successTxns = success;
        failedTxns = failed;
        totalRevenue = revenue;
      });
    } catch (e) {
      debugPrint('fetchOverviewStats error: $e');
    }
  }

  Future<void> _fetchRecentTransactions() async {
    try {
      final snap = await firestore
          .collection('transactions')
          .orderBy('datetime', descending: true)
          .limit(2)
          .get();

      final list = snap.docs.map((d) {
        final map = Map<String, dynamic>.from(d.data() as Map);
        map['id'] = d.id;
        return map;
      }).toList();

      setState(() {
        recentTxns = List<Map<String, dynamic>>.from(list);
      });
    } catch (e) {
      debugPrint('fetchRecentTransactions error: $e');
      setState(() => recentTxns = []);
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
      // Query by datetime (handle firestore Timestamp)
      final snap = await firestore
          .collection('transactions')
          .where('datetime', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .get();

      final Map<String, int> tmpCounts = {};

      for (var doc in snap.docs) {
        final data = doc.data();
        final ts = data['datetime'];
        DateTime dt;
        if (ts is Timestamp) {
          dt = ts.toDate();
        } else if (ts is DateTime) {
          dt = ts;
        } else if (ts is String) {
          // try parse ISO string (datetimeStr)
          try {
            dt = DateTime.parse(ts);
          } catch (_) {
            dt = DateTime.now();
          }
        } else {
          dt = DateTime.now();
        }

        final key = _formatDateKey(dt);
        tmpCounts[key] = (tmpCounts[key] ?? 0) + 1;
      }

      // ensure all days in the range are present (even zero)
      for (int i = 0; i < days; i++) {
        final day = start.add(Duration(days: i));
        final key = _formatDateKey(day);
        tmpCounts.putIfAbsent(key, () => 0);
      }

      // sort keys
      final sorted = Map.fromEntries(
        tmpCounts.entries.toList()..sort(
          (a, b) => DateTime.parse(a.key).compareTo(DateTime.parse(b.key)),
        ),
      );

      setState(() {
        countsPerDay = Map<String, int>.from(sorted);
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
      // adjust to your login route — placeholder pushReplacement
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const SizedBox()));
    }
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
          'Transactions Dashboard',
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
              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Transaction Overview',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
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

              // Four small cards
              GridView.count(
                crossAxisCount: isWide ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.4,
                children: [
                  _smallStatCard(
                    icon: Icons.receipt_long,
                    label: 'Total Txns',
                    value: totalTxns.toString(),
                    color: Colors.blueAccent,
                  ),
                  _smallStatCard(
                    icon: Icons.check_circle,
                    label: 'Success',
                    value: successTxns.toString(),
                    color: Colors.green,
                  ),
                  _smallStatCard(
                    icon: Icons.cancel,
                    label: 'Failed',
                    value: failedTxns.toString(),
                    color: Colors.redAccent,
                  ),
                  _smallStatCard(
                    icon: Icons.attach_money,
                    label: 'Revenue',
                    value: 'MWK ${totalRevenue.toStringAsFixed(0)}',
                    color: Colors.orangeAccent,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Recent transactions section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AllTransactionsPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.list_alt),
                    label: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _recentTransactionsList(),

              const SizedBox(height: 18),

              // Chart controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Transactions (by day)',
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
                  boxShadow: const [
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
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Data is sourced from transactions collection (datetime field).',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ),
            ],
          ),
        ),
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

  Widget _recentTransactionsList() {
    if (recentTxns.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text('No recent transactions.'),
      );
    }

    return Column(
      children: recentTxns.map((d) {
        final provider = d['provider'] ?? d['meta']?['provider'] ?? '';
        final method = d['method'] ?? '';
        final amount = d['amount'] ?? 0;
        final status = d['status'] ?? '';
        final datetimeField = d['datetime'] ?? d['datetimeStr'] ?? '';
        String dateStr;
        if (datetimeField is Timestamp) {
          dateStr = (datetimeField as Timestamp).toDate().toLocal().toString();
        } else if (datetimeField is DateTime) {
          dateStr = datetimeField.toLocal().toString();
        } else {
          dateStr = datetimeField.toString();
        }

        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              radius: 26,
              backgroundColor: Colors.blue.shade50,
              child: const Icon(Icons.receipt_long, color: Colors.blue),
            ),
            title: Text(
              'MWK $amount',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '$provider • $method\n${_shortDateDisplay(dateStr)}',
            ),
            isThreeLine: true,
            trailing: Text(
              status.toString(),
              style: TextStyle(
                color: status.toString().toLowerCase() == 'success'
                    ? Colors.green
                    : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  String _shortDateDisplay(String raw) {
    try {
      if (raw.isEmpty) return '';
      final dt = DateTime.parse(raw);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw.toString().split('.').first;
    }
  }

  Widget _buildBarChart() {
    final keys = countsPerDay.keys.toList();
    final values = countsPerDay.values.toList();
    final maxVal = values.isEmpty
        ? 1
        : (values.reduce((a, b) => a > b ? a : b));
    final groups = <BarChartGroupData>[];

    for (int i = 0; i < keys.length; i++) {
      final v = values[i].toDouble();
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: v,
              width: keys.length > 20 ? 6 : 10,
              borderRadius: BorderRadius.circular(6),
              color: Colors.blueAccent,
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
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 48,
              getTitlesWidget: (double value, TitleMeta meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= keys.length)
                  return const SizedBox.shrink();
                final label = _shortLabel(keys[idx]);
                final shouldRotate = keys.length > 8;
                final labelWidget = Text(
                  label,
                  style: const TextStyle(fontSize: 10),
                );
                final child = shouldRotate
                    ? Transform.rotate(angle: -0.6, child: labelWidget)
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
        barGroups: groups,
      ),
      swapAnimationDuration: const Duration(milliseconds: 400),
    );
  }
}

/// All transactions page (View All)
class AllTransactionsPage extends StatelessWidget {
  const AllTransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Transactions'),
        backgroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('transactions')
            .orderBy('datetime', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
            return const Center(child: Text('No transactions found.'));

          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, idx) {
              final d = docs[idx].data() as Map<String, dynamic>;
              final txnId = d['txnId'] ?? '';
              final amount = d['amount'] ?? 0;
              final method = d['method'] ?? '';
              final provider = d['provider'] ?? d['meta']?['provider'] ?? '';
              final status = d['status'] ?? '';
              final datetimeField = d['datetime'] ?? d['datetimeStr'] ?? '';
              String dateStr;
              if (datetimeField is Timestamp)
                dateStr = (datetimeField as Timestamp)
                    .toDate()
                    .toLocal()
                    .toString();
              else if (datetimeField is DateTime)
                dateStr = datetimeField.toLocal().toString();
              else
                dateStr = datetimeField.toString();

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade50,
                    child: const Icon(Icons.receipt_long, color: Colors.blue),
                  ),
                  title: Text(
                    'MWK $amount',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '$provider • $method\nTxn: $txnId\n${_shortDateDisplayStatic(dateStr)}',
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    status.toString(),
                    style: TextStyle(
                      color: status.toString().toLowerCase() == 'success'
                          ? Colors.green
                          : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  static String _shortDateDisplayStatic(String raw) {
    try {
      if (raw.isEmpty) return '';
      final dt = DateTime.parse(raw);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw.toString().split('.').first;
    }
  }
}
