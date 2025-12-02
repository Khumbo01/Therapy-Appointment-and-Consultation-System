import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EditTherapistProfileScreen extends StatefulWidget {
  @override
  _EditTherapistProfileScreenState createState() =>
      _EditTherapistProfileScreenState();
}

class _EditTherapistProfileScreenState
    extends State<EditTherapistProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final _formKey = GlobalKey<FormState>();

  // Controllers for all therapist fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController specialtyController = TextEditingController();
  final TextEditingController qualificationController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController languagesController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final TextEditingController profileImageController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTherapistData();
  }

  Future<void> _loadTherapistData() async {
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("therapists")
        .doc(user!.uid)
        .get();

    if (doc.exists) {
      final data = doc.data()!;
      nameController.text = data["name"] ?? "";
      emailController.text = data["email"] ?? "";
      specialtyController.text = data["specialty"] ?? "";
      qualificationController.text = data["qualification"] ?? "";
      experienceController.text = data["experience"] ?? "";
      languagesController.text = data["languages"] ?? "";
      genderController.text = data["gender"] ?? "";
      bioController.text = data["bio"] ?? "";
      profileImageController.text =
          data["profileImage"] ?? "images/Unknown_person.jpg";
    }

    setState(() => isLoading = false);
  }

  Future<void> _saveTherapistData() async {
    if (!_formKey.currentState!.validate()) return;

    await FirebaseFirestore.instance
        .collection("therapists")
        .doc(user!.uid)
        .update({
          "name": nameController.text.trim(),
          "email": emailController.text.trim(),
          "specialty": specialtyController.text.trim(),
          "qualification": qualificationController.text.trim(),
          "experience": experienceController.text.trim(),
          "languages": languagesController.text.trim(),
          "gender": genderController.text.trim(),
          "bio": bioController.text.trim(),
          "profileImage": profileImageController.text.trim(),
        });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile updated successfully!")),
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
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Therapist Profile",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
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
                child: Text("Edit Text", style: TextStyle(color: Colors.blue)),
              ),

              const SizedBox(height: 20),

              // Full Name
              TextFormField(
                controller: nameController,
                decoration: themedInput("Full Name"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter full name" : null,
              ),
              const SizedBox(height: 20),

              // Email
              TextFormField(
                controller: emailController,
                decoration: themedInput("Email"),
              ),
              const SizedBox(height: 20),

              // Specialty
              TextFormField(
                controller: specialtyController,
                decoration: themedInput("Specialty"),
              ),
              const SizedBox(height: 20),

              // Qualification
              TextFormField(
                controller: qualificationController,
                decoration: themedInput("Qualification"),
              ),
              const SizedBox(height: 20),

              // Experience
              TextFormField(
                controller: experienceController,
                decoration: themedInput("Experience"),
              ),
              const SizedBox(height: 20),

              // Languages
              TextFormField(
                controller: languagesController,
                decoration: themedInput("Languages Spoken"),
              ),
              const SizedBox(height: 20),

              // Gender
              TextFormField(
                controller: genderController,
                decoration: themedInput("Gender"),
              ),
              const SizedBox(height: 20),

              // Bio
              TextFormField(
                controller: bioController,
                decoration: themedInput("Therapist Bio"),
                maxLines: 3,
              ),
              const SizedBox(height: 30),

              // Save Button
              ElevatedButton.icon(
                onPressed: _saveTherapistData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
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
