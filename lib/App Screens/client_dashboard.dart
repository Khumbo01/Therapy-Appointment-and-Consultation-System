import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Screens/client_appointment_screen.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

class ClientDashboard extends StatefulWidget {
  @override
  _ClientDashboardState createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  String clientName = "";
  String clientImage = "";
  bool isLoadingUser = true;

  final user = FirebaseAuth.instance.currentUser;
  bool hasNotifications = false;
  List<String> catNames = ["Child", "Marriage", "Trauma", "Addiction"];

  List<Icon> catIcons = [
    Icon(MdiIcons.humanChild, color: Colors.blue, size: 30),
    Icon(MdiIcons.heartBroken, color: Colors.blue, size: 30),
    Icon(MdiIcons.faceMan, color: Colors.blue, size: 30),
    Icon(MdiIcons.cigar, color: Colors.blue, size: 30),
  ];

  Stream<QuerySnapshot> getTherapists() {
    return FirebaseFirestore.instance.collection('therapists').snapshots();
  }

  String? selectedCategory;
  String searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkNotifications();
    _loadClientInfo();
  }

  Future<void> _loadClientInfo() async {
    final firestore = FirebaseFirestore.instance;

    try {
      final userDoc = await firestore.collection('users').doc(user!.uid).get();

      if (userDoc.exists) {
        final data = userDoc.data()!;
        setState(() {
          clientName = data["name"] ?? "Client";
          clientImage = data["profileImage"] ?? "";
          isLoadingUser = false;
        });
      }
    } catch (e) {
      print("Error loading client data: $e");
      setState(() => isLoadingUser = false);
    }
  }

  Future<void> _checkNotifications() async {
    final firestore = FirebaseFirestore.instance;
    final notifications = await firestore
        .collection('notifications')
        .where('therapistId', isEqualTo: user!.uid)
        .where('isRead', isEqualTo: false)
        .get();

    setState(() {
      hasNotifications = notifications.docs.isNotEmpty;
    });
  }

  void _showNotificationsPopup(BuildContext context) async {
    final firestore = FirebaseFirestore.instance;
    final snapshot = await firestore
        .collection('notifications')
        .where('therapistId', isEqualTo: user!.uid)
        .get();

    if (snapshot.docs.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No new notifications")));
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Notifications"),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: snapshot.docs.map((doc) {
                final data = doc.data();
                return ListTile(
                  leading: const Icon(
                    Icons.notifications,
                    color: Colors.blueAccent,
                  ),
                  title: Text(data['message'] ?? ''),
                  subtitle: Text(
                    (data['timestamp'] as Timestamp)
                        .toDate()
                        .toString()
                        .substring(0, 16),
                    style: const TextStyle(color: Colors.black54),
                  ),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                firestore
                    .collection('notifications')
                    .where('therapistId', isEqualTo: user!.uid)
                    .get()
                    .then((snap) {
                      for (var doc in snap.docs) {
                        doc.reference.update({'isRead': true});
                      }
                    });
                setState(() {
                  hasNotifications = false;
                });
              },
              child: const Text(
                "Mark all as read",
                style: TextStyle(color: Colors.blueAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.blue,
        title: const Text(
          "Home",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade300,
            height: 1.5, // subtle line below appbar
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// HEADER
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    backgroundImage: clientImage.isNotEmpty
                        ? AssetImage(clientImage)
                        : null,
                    child: clientImage.isEmpty
                        ? const Icon(Icons.person, size: 32, color: Colors.grey)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isLoadingUser ? "Loading..." : "Welcome, $clientName",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.black26, thickness: 1, height: 30),

            /// 🔍 Search Bar
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextFormField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() => searchQuery = value.toLowerCase());
                },
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                  border: InputBorder.none,
                  hintText: "Search therapist or specialty...",
                  prefixIcon: Icon(Icons.search, color: Colors.blue, size: 25),
                ),
              ),
            ),

            /// 🧠 Category Section
            const Padding(
              padding: EdgeInsets.only(left: 5, bottom: 10),
              child: Text(
                "Specialties",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),

            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: catNames.length,
                itemBuilder: (context, index) {
                  bool isSelected = selectedCategory == catNames[index];
                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedCategory = isSelected ? null : catNames[index];
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            height: 65,
                            width: 65,
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.blue : Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child: IconTheme(
                                data: IconThemeData(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.blue,
                                ),
                                child: catIcons[index],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            catNames[index],
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: isSelected ? Colors.blue : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            /// 👩‍⚕️ Therapists Section
            const Padding(
              padding: EdgeInsets.only(left: 5),
              child: Text(
                "Our Best Therapists",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),

            const SizedBox(height: 10),

            StreamBuilder<QuerySnapshot>(
              stream: getTherapists(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No therapists found"));
                }

                final allDocs = snapshot.data!.docs;
                final doctors = allDocs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return {
                    "uid": doc.id,
                    "name": data["name"] ?? "Unknown",
                    "specialty": data["specialty"] ?? "N/A",
                    "image":
                        data["profileImage"] ?? "assets/images/doctor1.jpg",
                    "rating": (data["stats"]?["rating"] ?? 0).toString(),
                    "description": data["description"] ?? "",
                  };
                }).toList();

                final filteredDoctors = doctors.where((doc) {
                  final name = (doc["name"] as String).toLowerCase();
                  final specialty = (doc["specialty"] as String).toLowerCase();
                  final matchesSearch =
                      searchQuery.isEmpty ||
                      name.contains(searchQuery) ||
                      specialty.contains(searchQuery);
                  final matchesCategory =
                      selectedCategory == null ||
                      specialty.contains(selectedCategory!.toLowerCase());
                  return matchesSearch && matchesCategory;
                }).toList();

                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: filteredDoctors.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final doctor = filteredDoctors[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DoctorDetailPage(doctor: doctor),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.all(10),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            CircleAvatar(
                              radius: 35,
                              backgroundImage: AssetImage("${doctor["image"]}"),
                            ),
                            Text(
                              doctor["name"]!,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              doctor["specialty"]!,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                            ),

                            /// NEW — View Button
                            const SizedBox(height: 8),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.blue),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        DoctorDetailPage(doctor: doctor),
                                  ),
                                );
                              },
                              child: const Text(
                                "View",
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
