import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Screens/editprofilescreen.dart';
import 'package:flutter_firebase_project/App%20Screens/edittherapistprofilescreen.dart';
import 'package:flutter_firebase_project/App%20Screens/therapist_scedule_screen.dart';
import 'package:flutter_firebase_project/Login%20Signup/Screen/login.dart';
import 'package:flutter_firebase_project/Login%20With%20Google/google_auth.dart';

class SettingsScreen extends StatelessWidget {
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(top: 50, left: 20, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Settings",
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 30),

            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .doc(user?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Text("Loading...");
                }

                final userData = snapshot.data!.data() as Map<String, dynamic>;
                final profileImage =
                    userData['profileImage'] ?? 'images/Unknown_person.jpg';

                return ListTile(
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(profileImage),
                  ),
                  title: Text(
                    userData["name"] ?? "Unknown User",
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 25),
                  ),
                  subtitle: Text(userData["email"] ?? "No email"),
                );
              },
            ),
            Divider(height: 50),
            ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EditProfileScreen()),
                );
              },
              leading: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.person,
                  color: Colors.blue,
                  size: 35,
                ),
              ),
              title: Text(
                "Profile",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
              ),
              trailing: Icon(Icons.arrow_forward_ios_rounded),
            ),

            SizedBox(height: 30),
            ListTile(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Row(
                      children: const [
                        Icon(Icons.policy, color: Colors.deepPurple, size: 35),
                        SizedBox(width: 8),
                        Text("Terms And Conditions"),
                      ],
                    ),
                    content: const Text(
                      "At St John Mental Clinic, your privacy is our top priority.\n\n"
                      "• All therapy records are confidential.\n"
                      "• Data is encrypted and securely stored.\n"
                      "• We never share your information without consent.\n"
                      "• Our system complies with medical privacy standards.",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                );
              },
              leading: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.policy, color: Colors.deepPurple, size: 35),
              ),
              title: Text(
                "Terms and Condictions",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
              ),
              trailing: Icon(Icons.arrow_forward_ios_rounded),
            ),
            SizedBox(height: 30),
            // --- Privacy ---
            ListTile(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Row(
                      children: const [
                        Icon(Icons.privacy_tip_outlined, color: Colors.indigo),
                        SizedBox(width: 8),
                        Text("Privacy Policy"),
                      ],
                    ),
                    content: const Text(
                      "At St John Mental Clinic, your privacy is our top priority.\n\n"
                      "• All therapy records are confidential.\n"
                      "• Data is encrypted and securely stored.\n"
                      "• We never share your information without consent.\n"
                      "• Our system complies with medical privacy standards.",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                );
              },
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.privacy_tip_outlined,
                  color: Colors.indigo,
                  size: 35,
                ),
              ),
              title: const Text(
                "Privacy",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
            ),
            SizedBox(height: 30),

            // --- General Info ---
            ListTile(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Row(
                      children: const [
                        Icon(
                          Icons.settings_suggest_outlined,
                          color: Colors.green,
                        ),
                        SizedBox(width: 8),
                        Text("General Information"),
                      ],
                    ),
                    content: const Text(
                      "This therapy app helps you conveniently manage your mental health journey:\n\n"
                      "• Browse licensed therapists by specialty.\n"
                      "• Book and manage your therapy appointments.\n"
                      "• Receive reminders and hospital announcements.\n"
                      "• Access support services whenever needed.",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                );
              },
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.settings_suggest_outlined,
                  color: Colors.green,
                  size: 35,
                ),
              ),
              title: const Text(
                "General Info",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
            ),
            SizedBox(height: 30),

            // --- About Us ---
            ListTile(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Row(
                      children: const [
                        Icon(Icons.info_outline_rounded, color: Colors.orange),
                        SizedBox(width: 8),
                        Text("About Us"),
                      ],
                    ),
                    content: const Text(
                      "Welcome to St John Mental Clinic Therapy App.\n\n"
                      "Our mission is to provide accessible and compassionate mental health services. "
                      "We connect patients with licensed professionals who specialize in different areas of therapy.\n\n"
                      "With this app, you can:\n"
                      "• Book and track your sessions.\n"
                      "• Stay informed with notifications.\n"
                      "• Receive continuous support on your mental health journey.",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text("Close"),
                      ),
                    ],
                  ),
                );
              },
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: Colors.orange,
                  size: 35,
                ),
              ),
              title: const Text(
                "About Us",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
            ),
            SizedBox(height: 30),

            Divider(height: 40),
            ListTile(
              onTap: () async {
                bool? confirm = await showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Confirm Logout"),
                    content: const Text("Are you sure you want to log out?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text("Logout"),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  try {
                    // ✅ Sign out from Firebase (works on both web and mobile)
                    await FirebaseAuth.instance.signOut();

                    // ✅ Clear navigation stack and go to LoginScreen
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                        (route) => false,
                      );
                    }
                  } catch (e) {
                    // 🧩 Optional: show error message if logout fails
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Logout failed: $e")),
                    );
                  }
                }
              },
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.redAccent.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_outlined,
                  color: Colors.redAccent,
                  size: 35,
                ),
              ),
              title: const Text(
                "Log Out",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
