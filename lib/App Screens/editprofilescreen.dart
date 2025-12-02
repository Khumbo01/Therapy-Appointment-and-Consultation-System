import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final _formKey = GlobalKey<FormState>();

  // Controllers for all fields
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  TextEditingController genderController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController emergencyNameController = TextEditingController();
  TextEditingController emergencyPhoneController = TextEditingController();
  TextEditingController concernController = TextEditingController();
  TextEditingController profileImageController = TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();

    if (doc.exists) {
      final data = doc.data()!;
      nameController.text = data['name'] ?? '';
      emailController.text = data['email'] ?? '';
      ageController.text = data['age'] ?? '';
      genderController.text = data['gender'] ?? '';
      phoneController.text = data['phone'] ?? '';
      addressController.text = data['address'] ?? '';
      emergencyNameController.text = data['emergency_contact_name'] ?? '';
      emergencyPhoneController.text = data['emergency_contact_phone'] ?? '';
      concernController.text = data['concern'] ?? '';
      profileImageController.text = data['profileImage'] ?? '';
    }

    setState(() => isLoading = false);
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
      "name": nameController.text.trim(),
      "email": emailController.text.trim(),
      "age": ageController.text.trim(),
      "gender": genderController.text.trim(),
      "phone": phoneController.text.trim(),
      "address": addressController.text.trim(),
      "emergency_contact_name": emergencyNameController.text.trim(),
      "emergency_contact_phone": emergencyPhoneController.text.trim(),
      "concern": concernController.text.trim(),
      "profileImage": profileImageController.text.trim(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );

    Navigator.pop(context);
  }

  InputDecoration themedInput(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Profile",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Profile Picture
              CircleAvatar(
                radius: 50,
                backgroundImage: AssetImage(
                  profileImageController.text.isNotEmpty
                      ? profileImageController.text
                      : "images/Unknown_person.jpg",
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  "Change Text",
                  style: TextStyle(color: Colors.blue.shade700),
                ),
              ),
              const SizedBox(height: 20),

              // Full Name
              TextFormField(
                controller: nameController,
                decoration: themedInput("Full Name"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter your name" : null,
              ),
              const SizedBox(height: 20),

              // Email
              TextFormField(
                controller: emailController,
                decoration: themedInput("Email"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter your email" : null,
              ),
              const SizedBox(height: 20),

              // Age
              TextFormField(
                controller: ageController,
                decoration: themedInput("Age"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter your age" : null,
              ),
              const SizedBox(height: 20),

              // Gender
              TextFormField(
                controller: genderController,
                decoration: themedInput("Gender"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter your gender" : null,
              ),
              const SizedBox(height: 20),

              // Phone
              TextFormField(
                controller: phoneController,
                decoration: themedInput("Phone Number"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter your phone" : null,
              ),
              const SizedBox(height: 20),

              // Address
              TextFormField(
                controller: addressController,
                decoration: themedInput("Address"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter your address" : null,
              ),
              const SizedBox(height: 20),

              // Emergency Contact Name
              TextFormField(
                controller: emergencyNameController,
                decoration: themedInput("Emergency Contact Name"),
                validator: (val) => val == null || val.isEmpty
                    ? "Enter emergency contact name"
                    : null,
              ),
              const SizedBox(height: 20),

              // Emergency Contact Phone
              TextFormField(
                controller: emergencyPhoneController,
                decoration: themedInput("Emergency Contact Phone"),
                validator: (val) => val == null || val.isEmpty
                    ? "Enter emergency contact phone"
                    : null,
              ),
              const SizedBox(height: 20),

              // Main Concern
              TextFormField(
                controller: concernController,
                decoration: themedInput("Your Concern"),
                maxLines: 2,
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter your concern" : null,
              ),
              const SizedBox(height: 30),

              // Save Button
              ElevatedButton.icon(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                    horizontal: 30,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.save, color: Colors.white),
                label: const Text(
                  "Save Changes",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
