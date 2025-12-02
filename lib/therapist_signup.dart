import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/Login Signup/Widget/button.dart';
import 'package:flutter_firebase_project/Login Signup/Widget/snack_bar.dart';
import 'package:flutter_firebase_project/Login Signup/Widget/text_field.dart';

class TherapistSignUpScreen extends StatefulWidget {
  const TherapistSignUpScreen({super.key});

  @override
  State<TherapistSignUpScreen> createState() => _TherapistSignUpScreenState();
}

class _TherapistSignUpScreenState extends State<TherapistSignUpScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // controllers for all input fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController specialtyController = TextEditingController();
  final TextEditingController qualificationController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController languagesController = TextEditingController();
  final TextEditingController bioController = TextEditingController();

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
    specialtyController.dispose();
    qualificationController.dispose();
    experienceController.dispose();
    genderController.dispose();
    languagesController.dispose();
    bioController.dispose();
    super.dispose();
  }

  /// 🔹 CREATE THERAPIST
  void signUpTherapist() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final specialty = specialtyController.text.trim();
    final qualification = qualificationController.text.trim();
    final experience = experienceController.text.trim();
    final gender = genderController.text.trim();
    final languages = languagesController.text.trim();
    final bio = bioController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        specialty.isEmpty ||
        qualification.isEmpty ||
        experience.isEmpty ||
        gender.isEmpty ||
        languages.isEmpty ||
        bio.isEmpty) {
      showSnackBar(context, "Please fill in all fields");
      return;
    }

    setState(() => isLoading = true);

    try {
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      final uid = userCredential.user!.uid;

      await FirebaseFirestore.instance.collection("therapists").doc(uid).set({
        "uid": uid,
        "name": name,
        "email": email,
        "specialty": specialty,
        "qualification": qualification,
        "experience": experience,
        "gender": gender,
        "languages": languages,
        "bio": bio,
        "role": "therapist",
        "profileImage": "images/doctor1.jpg",
        "createdAt": FieldValue.serverTimestamp(),
      });

      showSnackBar(context, "Therapist created successfully");

      nameController.clear();
      emailController.clear();
      passwordController.clear();
      specialtyController.clear();
      qualificationController.clear();
      experienceController.clear();
      genderController.clear();
      languagesController.clear();
      bioController.clear();
    } on FirebaseAuthException catch (e) {
      showSnackBar(context, e.message ?? "Authentication error");
    } catch (e) {
      showSnackBar(context, e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> updateTherapist(
    String uid,
    Map<String, dynamic> updatedData,
  ) async {
    await FirebaseFirestore.instance
        .collection('therapists')
        .doc(uid)
        .update(updatedData);
    showSnackBar(context, 'Therapist updated successfully');
  }

  Future<void> deleteTherapist(String uid) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Therapist"),
        content: const Text("Are you sure you want to delete this therapist?"),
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
      await FirebaseFirestore.instance
          .collection('therapists')
          .doc(uid)
          .delete();
      showSnackBar(context, "Therapist deleted successfully");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Therapist Management"),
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
            Tab(icon: Icon(Icons.person_add), text: "Add Therapist"),
            Tab(icon: Icon(Icons.group), text: "Manage Therapists"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildAddTherapistTab(), _buildManageTherapistsTab()],
      ),
    );
  }

  /// TAB 1: Add Therapist
  Widget _buildAddTherapistTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextFieldInpute(
            textEditingController: nameController,
            hintText: "Full Name",
            icon: Icons.person,
          ),
          const SizedBox(height: 6),
          TextFieldInpute(
            textEditingController: emailController,
            hintText: "Email",
            icon: Icons.email,
          ),
          const SizedBox(height: 6),
          TextFieldInpute(
            isPass: true,
            textEditingController: passwordController,
            hintText: "Password",
            icon: Icons.lock,
          ),
          const SizedBox(height: 6),
          TextFieldInpute(
            textEditingController: specialtyController,
            hintText: "Specialty",
            icon: Icons.medical_services,
          ),
          const SizedBox(height: 6),
          TextFieldInpute(
            textEditingController: qualificationController,
            hintText: "Qualification",
            icon: Icons.school,
          ),
          const SizedBox(height: 6),
          TextFieldInpute(
            textEditingController: experienceController,
            hintText: "Experience (e.g., 5 years)",
            icon: Icons.work,
          ),
          const SizedBox(height: 6),
          TextFieldInpute(
            textEditingController: genderController,
            hintText: "Gender",
            icon: Icons.wc,
          ),
          const SizedBox(height: 6),
          TextFieldInpute(
            textEditingController: languagesController,
            hintText: "Languages (comma separated)",
            icon: Icons.language,
          ),
          const SizedBox(height: 6),
          TextFieldInpute(
            textEditingController: bioController,
            hintText: "Short Bio",
            icon: Icons.info,
          ),
          const SizedBox(height: 6),
          isLoading
              ? const CircularProgressIndicator()
              : MyButton(text: "Create Therapist", onTab: signUpTherapist),
        ],
      ),
    );
  }

  /// TAB 2: Manage Therapists
  Widget _buildManageTherapistsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('therapists').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final therapists = snapshot.data!.docs;
        if (therapists.isEmpty)
          return const Center(child: Text("No therapists found."));

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: therapists.length,
          itemBuilder: (context, index) {
            final data = therapists[index].data() as Map<String, dynamic>;
            final uid = therapists[index].id;
            return Card(
              elevation: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: AssetImage(
                    data['profileImage'] ?? 'images/doctor1.jpg',
                  ),
                ),
                title: Text(data['name'] ?? 'Unknown'),
                subtitle: Text(
                  "${data['specialty'] ?? 'N/A'}\n${data['qualification'] ?? ''}\n${data['experience'] ?? ''}",
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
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
                      onPressed: () => deleteTherapist(uid),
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

  void _showEditDialog(String uid, Map<String, dynamic> data) {
    final nameCtrl = TextEditingController(text: data['name']);
    final specialtyCtrl = TextEditingController(text: data['specialty']);
    final qualificationCtrl = TextEditingController(
      text: data['qualification'],
    );
    final experienceCtrl = TextEditingController(text: data['experience']);
    final genderCtrl = TextEditingController(text: data['gender']);
    final languagesCtrl = TextEditingController(text: data['languages']);
    final bioCtrl = TextEditingController(text: data['bio']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Therapist"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: specialtyCtrl,
                decoration: const InputDecoration(labelText: "Specialty"),
              ),
              TextField(
                controller: qualificationCtrl,
                decoration: const InputDecoration(labelText: "Qualification"),
              ),
              TextField(
                controller: experienceCtrl,
                decoration: const InputDecoration(labelText: "Experience"),
              ),
              TextField(
                controller: genderCtrl,
                decoration: const InputDecoration(labelText: "Gender"),
              ),
              TextField(
                controller: languagesCtrl,
                decoration: const InputDecoration(labelText: "Languages"),
              ),
              TextField(
                controller: bioCtrl,
                decoration: const InputDecoration(labelText: "Bio"),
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
            onPressed: () {
              updateTherapist(uid, {
                'name': nameCtrl.text.trim(),
                'specialty': specialtyCtrl.text.trim(),
                'qualification': qualificationCtrl.text.trim(),
                'experience': experienceCtrl.text.trim(),
                'gender': genderCtrl.text.trim(),
                'languages': languagesCtrl.text.trim(),
                'bio': bioCtrl.text.trim(),
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
