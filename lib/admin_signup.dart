import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/Login%20Signup/Widget/button.dart';
import 'package:flutter_firebase_project/Login%20Signup/Widget/snack_bar.dart';
import 'package:flutter_firebase_project/Login%20Signup/Widget/text_field.dart';

class AdminSignUpScreen extends StatefulWidget {
  const AdminSignUpScreen({super.key});

  @override
  State<AdminSignUpScreen> createState() => _AdminSignUpScreenState();
}

class _AdminSignUpScreenState extends State<AdminSignUpScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  /// 🔹 CREATE ADMIN
  void signUpAdmin() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      showSnackBar(context, "Please fill in all fields");
      return;
    }

    setState(() => isLoading = true);

    try {
      // Create Firebase Authentication user
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final uid = userCredential.user!.uid;

      // Save to Firestore
      await FirebaseFirestore.instance.collection("admins").doc(uid).set({
        "uid": uid,
        "name": name,
        "email": email,
        "role": "admin",
        "profileImage": "images/Unknown_person.jpg",
        "createdAt": FieldValue.serverTimestamp(),
      });

      showSnackBar(context, "Admin account created successfully");

      nameController.clear();
      emailController.clear();
      passwordController.clear();
    } on FirebaseAuthException catch (e) {
      showSnackBar(context, e.message ?? "Authentication error");
    } catch (e) {
      showSnackBar(context, e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// 🔹 UPDATE ADMIN
  Future<void> updateAdmin(String uid, String newName, String newEmail) async {
    await FirebaseFirestore.instance.collection('admins').doc(uid).update({
      'name': newName,
      'email': newEmail,
    });
    showSnackBar(context, 'Admin updated successfully');
  }

  /// 🔹 DELETE ADMIN
  Future<void> deleteAdmin(String uid) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Admin"),
        content: const Text("Are you sure you want to delete this admin?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance.collection('admins').doc(uid).delete();
      showSnackBar(context, "Admin deleted successfully");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Management"),
        centerTitle: true,
        elevation: 6,
        shadowColor: Colors.grey.withOpacity(0.4),
        backgroundColor: Colors.white,
        titleTextStyle: const TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blueAccent,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(icon: Icon(Icons.person_add), text: "Add Admin"),
            Tab(icon: Icon(Icons.group), text: "Manage Admin"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildAddAdminTab(), _buildManageAdminsTab()],
      ),
    );
  }

  /// 🧩 TAB 1 — Add Admin
  Widget _buildAddAdminTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextFieldInpute(
            textEditingController: nameController,
            hintText: "Full Name",
            icon: Icons.person,
          ),
          const SizedBox(height: 10),
          TextFieldInpute(
            textEditingController: emailController,
            hintText: "Email",
            icon: Icons.email,
          ),
          const SizedBox(height: 10),
          TextFieldInpute(
            isPass: true,
            textEditingController: passwordController,
            hintText: "Password",
            icon: Icons.lock,
          ),
          const SizedBox(height: 20),
          isLoading
              ? const CircularProgressIndicator()
              : MyButton(text: "Create Admin", onTab: signUpAdmin),
        ],
      ),
    );
  }

  /// 🧩 TAB 2 — Manage Admins
  Widget _buildManageAdminsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('admins')
          // Removed .orderBy('createdAt') so all docs show, even without that field
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No admins found."));
        }

        final admins = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: admins.length,
          itemBuilder: (context, index) {
            final admin = admins[index].data() as Map<String, dynamic>;
            final uid = admins[index].id;
            final name = admin['name'] ?? 'Unknown';
            final email = admin['email'] ?? 'No email';

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: AssetImage(
                    admin['profileImage'] ?? 'images/Unknown_person.jpg',
                  ),
                ),
                title: Text(name),
                subtitle: Text(email),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueAccent),
                      onPressed: () => _showEditDialog(uid, name, email),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => deleteAdmin(uid),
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

  /// ✏️ Edit Dialog for Updating Admin Info
  void _showEditDialog(String uid, String currentName, String currentEmail) {
    final nameCtrl = TextEditingController(text: currentName);
    final emailCtrl = TextEditingController(text: currentEmail);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Admin"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              updateAdmin(uid, nameCtrl.text.trim(), emailCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
