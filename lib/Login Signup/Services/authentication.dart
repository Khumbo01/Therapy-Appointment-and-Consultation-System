import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ------------------ SIGN UP ------------------
  Future<String> signUpUser({
    required String email,
    required String password,
    required String name,
    required String age,
    required String gender,
    required String phone,
    required String address,
    required String emergencyName,
    required String emergencyPhone,
    required String concern,
  }) async {
    try {
      // Basic validation
      if (email.isEmpty ||
          password.isEmpty ||
          name.isEmpty ||
          age.isEmpty ||
          gender.isEmpty ||
          phone.isEmpty ||
          address.isEmpty ||
          emergencyName.isEmpty ||
          emergencyPhone.isEmpty ||
          concern.isEmpty) {
        return "Please fill in all fields";
      }

      if (!email.contains("@") || !email.contains(".")) {
        return "Please enter a valid email";
      }

      if (password.length < 6) {
        return "Password must be at least 6 characters";
      }

      // Register user in Firebase Auth
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Force token refresh
      await credential.user?.getIdToken(true);

      // Save client profile to Firestore
      await _firestore.collection("users").doc(credential.user!.uid).set({
        "uid": credential.user!.uid,
        "email": email,
        "name": name,
        "age": age,
        "gender": gender,
        "phone": phone,
        "address": address,
        "emergency_contact_name": emergencyName,
        "emergency_contact_phone": emergencyPhone,
        "concern": concern,
        "role": "client",
        "created_at": Timestamp.now(),
      });

      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Firebase Auth error";
    } catch (e) {
      return e.toString();
    }
  }

  // ------------------ LOGIN ------------------
  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return "Please fill in all fields";
      }

      if (!email.contains("@") || !email.contains(".")) {
        return "Please enter a valid email";
      }

      if (password.length < 6) {
        return "Password must be at least 6 characters";
      }

      await _auth.signInWithEmailAndPassword(email: email, password: password);

      return "success";
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return "No account found for this email";
      } else if (e.code == 'wrong-password') {
        return "Incorrect password";
      } else if (e.code == 'invalid-credential') {
        return "Invalid email or password";
      } else {
        return e.message ?? "Authentication failed";
      }
    } catch (e) {
      return e.toString();
    }
  }

  // ------------------ GET USER ROLE ------------------
  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection("users").doc(uid).get();
      if (doc.exists) {
        return doc["role"] as String;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ------------------ LOGOUT ------------------
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
