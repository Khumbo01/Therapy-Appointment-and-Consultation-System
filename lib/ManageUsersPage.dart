import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/Login Signup/Widget/button.dart';
import 'package:flutter_firebase_project/Login Signup/Widget/snack_bar.dart';
import 'package:flutter_firebase_project/Login Signup/Widget/text_field.dart';

class Manageuserspage extends StatefulWidget {
  const Manageuserspage({super.key});

  @override
  State<Manageuserspage> createState() => _ManageuserspageState();
}

class _ManageuserspageState extends State<Manageuserspage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Controllers for creating a client
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController concernController = TextEditingController();
  final TextEditingController emergencyNameController = TextEditingController();
  final TextEditingController emergencyPhoneController =
      TextEditingController();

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
    phoneController.dispose();
    ageController.dispose();
    genderController.dispose();
    addressController.dispose();
    concernController.dispose();
    emergencyNameController.dispose();
    emergencyPhoneController.dispose();
    super.dispose();
  }

  /// 🔹 CREATE CLIENT
  void signUpClient() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      showSnackBar(context, "Please fill in name, email & password");
      return;
    }

    setState(() => isLoading = true);

    try {
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final uid = userCredential.user!.uid;

      await FirebaseFirestore.instance.collection("users").doc(uid).set({
        "uid": uid,
        "name": name,
        "email": email,
        "phone": phoneController.text.trim(),
        "age": ageController.text.trim(),
        "gender": genderController.text.trim(),
        "address": addressController.text.trim(),
        "concern": concernController.text.trim(),
        "emergency_contact_name": emergencyNameController.text.trim(),
        "emergency_contact_phone": emergencyPhoneController.text.trim(),
        "profileImage": "images/Unknown_person.jpg",
        "role": "client",
        "created_at": FieldValue.serverTimestamp(),
      });

      showSnackBar(context, "Client account created");

      _clearFormFields();
    } on FirebaseAuthException catch (e) {
      showSnackBar(context, e.message ?? "Authentication error");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _clearFormFields() {
    nameController.clear();
    emailController.clear();
    passwordController.clear();
    phoneController.clear();
    ageController.clear();
    genderController.clear();
    addressController.clear();
    concernController.clear();
    emergencyNameController.clear();
    emergencyPhoneController.clear();
  }

  /// 🔹 UPDATE CLIENT
  Future<void> updateClient(String uid, Map<String, dynamic> updates) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update(updates);
    showSnackBar(context, "Client updated successfully");
  }

  /// 🔹 DELETE CLIENT
  Future<void> deleteClient(String uid) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Client"),
        content: const Text("Are you sure you want to delete this client?"),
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
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
      showSnackBar(context, "Client deleted successfully");
    }
  }

  /// UI STARTS HERE ============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Client Management"),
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
            Tab(icon: Icon(Icons.person_add), text: "Add Client"),
            Tab(icon: Icon(Icons.group), text: "Manage Client"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildAddClientTab(), _buildManageClientsTab()],
      ),
    );
  }

  /// 🧩 TAB 1 — Add Client
  Widget _buildAddClientTab() {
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
          const SizedBox(height: 10),

          TextFieldInpute(
            textEditingController: phoneController,
            hintText: "Phone Number",
            icon: Icons.phone,
          ),
          const SizedBox(height: 10),
          TextFieldInpute(
            textEditingController: ageController,
            hintText: "Age",
            icon: Icons.cake,
          ),
          const SizedBox(height: 10),
          TextFieldInpute(
            textEditingController: genderController,
            hintText: "Gender",
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 10),
          TextFieldInpute(
            textEditingController: addressController,
            hintText: "Address",
            icon: Icons.location_on,
          ),
          const SizedBox(height: 10),
          TextFieldInpute(
            textEditingController: concernController,
            hintText: "Mental Health Concern",
            icon: Icons.health_and_safety,
          ),
          const SizedBox(height: 10),
          TextFieldInpute(
            textEditingController: emergencyNameController,
            hintText: "Emergency Contact Name",
            icon: Icons.person_pin,
          ),
          const SizedBox(height: 10),
          TextFieldInpute(
            textEditingController: emergencyPhoneController,
            hintText: "Emergency Contact Phone",
            icon: Icons.phone_enabled,
          ),

          const SizedBox(height: 20),
          isLoading
              ? const CircularProgressIndicator()
              : MyButton(text: "Create Client", onTab: signUpClient),
        ],
      ),
    );
  }

  /// 🧩 TAB 2 — Manage Clients
  Widget _buildManageClientsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where("role", isEqualTo: "client")
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());

        final clients = snapshot.data!.docs;
        if (clients.isEmpty)
          return const Center(child: Text("No clients found."));

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: clients.length,
          itemBuilder: (context, index) {
            final data = clients[index].data() as Map<String, dynamic>;
            final uid = clients[index].id;

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: AssetImage(
                    data["profileImage"] ?? "images/Unknown_person.jpg",
                  ),
                ),
                title: Text(data["name"] ?? "Unknown"),
                subtitle: Text("${data["email"]}\n${data["phone"]}"),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueAccent),
                      onPressed: () => _showEditDialog(uid, data),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => deleteClient(uid),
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

  /// ✏️ EDIT CLIENT POP-UP
  void _showEditDialog(String uid, Map<String, dynamic> clientData) {
    final nameCtrl = TextEditingController(text: clientData["name"]);
    final emailCtrl = TextEditingController(text: clientData["email"]);
    final phoneCtrl = TextEditingController(text: clientData["phone"]);
    final addressCtrl = TextEditingController(text: clientData["address"]);
    final ageCtrl = TextEditingController(text: clientData["age"]);
    final genderCtrl = TextEditingController(text: clientData["gender"]);
    final concernCtrl = TextEditingController(text: clientData["concern"]);
    final emergencyNameCtrl = TextEditingController(
      text: clientData["emergency_contact_name"],
    );
    final emergencyPhoneCtrl = TextEditingController(
      text: clientData["emergency_contact_phone"],
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Client"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Full Name"),
              ),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: "Phone Number"),
              ),
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(labelText: "Address"),
              ),
              TextField(
                controller: ageCtrl,
                decoration: const InputDecoration(labelText: "Age"),
              ),
              TextField(
                controller: genderCtrl,
                decoration: const InputDecoration(labelText: "Gender"),
              ),
              TextField(
                controller: concernCtrl,
                decoration: const InputDecoration(labelText: "Main Concern"),
              ),
              TextField(
                controller: emergencyNameCtrl,
                decoration: const InputDecoration(
                  labelText: "Emergency Contact Name",
                ),
              ),
              TextField(
                controller: emergencyPhoneCtrl,
                decoration: const InputDecoration(
                  labelText: "Emergency Contact Phone",
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .update({
                    "name": nameCtrl.text.trim(),
                    "email": emailCtrl.text.trim(),
                    "phone": phoneCtrl.text.trim(),
                    "address": addressCtrl.text.trim(),
                    "age": ageCtrl.text.trim(),
                    "gender": genderCtrl.text.trim(),
                    "concern": concernCtrl.text.trim(),
                    "emergency_contact_name": emergencyNameCtrl.text.trim(),
                    "emergency_contact_phone": emergencyPhoneCtrl.text.trim(),
                  });

              showSnackBar(context, "Client updated successfully");

              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
