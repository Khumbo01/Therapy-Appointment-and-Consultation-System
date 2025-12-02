import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_firebase_project/App Screens/main_screen.dart';
import 'package:flutter_firebase_project/Login Signup/Screen/login.dart';
import 'package:flutter_firebase_project/Login Signup/Services/authentication.dart';
import 'package:flutter_firebase_project/Login Signup/Widget/snack_bar.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController emergencyNameController = TextEditingController();
  final TextEditingController emergencyPhoneController =
      TextEditingController();
  final TextEditingController concernController = TextEditingController();

  bool isPasswordVisible = false;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    ageController.dispose();
    genderController.dispose();
    phoneController.dispose();
    addressController.dispose();
    emergencyNameController.dispose();
    emergencyPhoneController.dispose();
    concernController.dispose();
    super.dispose();
  }

  void signUpUser() async {
    setState(() => isLoading = true);

    String res = await AuthServices().signUpUser(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      name: nameController.text.trim(),
      age: ageController.text.trim(),
      gender: genderController.text.trim(),
      phone: phoneController.text.trim(),
      address: addressController.text.trim(),
      emergencyName: emergencyNameController.text.trim(),
      emergencyPhone: emergencyPhoneController.text.trim(),
      concern: concernController.text.trim(),
    );

    if (res == "success") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainScreen2()),
      );
    } else {
      setState(() => isLoading = false);
      showSnackBar(context, res);
    }
  }

  InputDecoration buildDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.blueAccent),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.black12),
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.blueAccent, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: size.height * 0.10,
                child: Image.asset('images/sjog.png', fit: BoxFit.contain),
              ),
              SizedBox(height: 10),

              Text(
                "Create Client Account",
                style: GoogleFonts.poppins(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B39EF),
                ),
              ),
              SizedBox(height: 6),

              Text(
                "Sign Up to Join",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.black54, fontSize: 16),
              ),
              SizedBox(height: 30),

              TextField(
                controller: nameController,
                decoration: buildDecoration("Full Name", Icons.person),
              ),
              SizedBox(height: 15),

              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: buildDecoration("Age", Icons.calendar_today),
              ),
              SizedBox(height: 15),

              TextField(
                controller: genderController,
                decoration: buildDecoration(
                  "Gender (Male/Female)",
                  Icons.group,
                ),
              ),
              SizedBox(height: 15),

              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: buildDecoration("Phone Number", Icons.phone),
              ),
              SizedBox(height: 15),

              TextField(
                controller: addressController,
                decoration: buildDecoration("Address", Icons.home),
              ),
              SizedBox(height: 15),

              TextField(
                controller: emergencyNameController,
                decoration: buildDecoration(
                  "Emergency Contact Name",
                  Icons.person_pin,
                ),
              ),
              SizedBox(height: 15),

              TextField(
                controller: emergencyPhoneController,
                keyboardType: TextInputType.phone,
                decoration: buildDecoration(
                  "Emergency Contact Phone",
                  Icons.phone_in_talk,
                ),
              ),
              SizedBox(height: 15),

              TextField(
                controller: concernController,
                decoration: buildDecoration(
                  "Mental Health Concern / Reason for Visit",
                  Icons.psychology,
                ),
              ),
              SizedBox(height: 15),

              TextField(
                controller: emailController,
                decoration: buildDecoration("Email Address", Icons.email),
              ),
              SizedBox(height: 15),

              TextField(
                controller: passwordController,
                obscureText: !isPasswordVisible,
                decoration: buildDecoration("Password", Icons.lock).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      isPasswordVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.blueAccent,
                    ),
                    onPressed: () =>
                        setState(() => isPasswordVisible = !isPasswordVisible),
                  ),
                ),
              ),
              SizedBox(height: 25),

              isLoading
                  ? CircularProgressIndicator()
                  : Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blueAccent, Color(0xFF4B39EF)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ElevatedButton(
                        onPressed: signUpUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          "Sign Up",
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
              SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have an account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                      );
                    },
                    child: Text(
                      "Log In",
                      style: GoogleFonts.poppins(
                        color: Color(0xFF4B39EF),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
