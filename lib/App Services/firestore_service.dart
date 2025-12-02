import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_firebase_project/Models/models.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// ------------------ USERS ------------------
  Future<void> addUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists ? UserModel.fromMap(doc.data()!) : null;
  }

  Future<void> updateUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).update(user.toMap());
  }

  Future<void> deleteUser(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }

  /// ------------------ THERAPISTS ------------------
  Future<void> addTherapist(TherapistModel therapist) async {
    await _db.collection('therapists').doc(therapist.uid).set(therapist.toMap());
  }

  Stream<List<TherapistModel>> getTherapists() {
    return _db.collection('therapists').snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => TherapistModel.fromMap(doc.data())).toList());
  }

  Future<void> updateTherapist(TherapistModel therapist) async {
    await _db.collection('therapists').doc(therapist.uid).update(therapist.toMap());
  }

  Future<void> deleteTherapist(String uid) async {
    await _db.collection('therapists').doc(uid).delete();
  }

  /// ------------------ SERVICES ------------------
  Future<void> addService(ServiceModel service) async {
    await _db.collection('services').doc(service.id).set(service.toMap());
  }

  Stream<List<ServiceModel>> getServices() {
    return _db.collection('services').snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => ServiceModel.fromMap(doc.data())).toList());
  }

  Future<void> updateService(ServiceModel service) async {
    await _db.collection('services').doc(service.id).update(service.toMap());
  }

  Future<void> deleteService(String id) async {
    await _db.collection('services').doc(id).delete();
  }

  /// ------------------ APPOINTMENTS ------------------
  Future<void> addAppointment(AppointmentModel appointment) async {
    await _db.collection('appointments').doc(appointment.id).set(appointment.toMap());
  }

  Stream<List<AppointmentModel>> getAppointments() {
    return _db.collection('appointments').snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => AppointmentModel.fromMap(doc.data())).toList());
  }

  Future<void> updateAppointment(AppointmentModel appointment) async {
    await _db.collection('appointments').doc(appointment.id).update(appointment.toMap());
  }

  Future<void> deleteAppointment(String id) async {
    await _db.collection('appointments').doc(id).delete();
  }

  /// ------------------ PAYMENTS ------------------
  Future<void> addPayment(PaymentModel payment) async {
    await _db.collection('payments').doc(payment.id).set(payment.toMap());
  }

  Stream<List<PaymentModel>> getPayments() {
    return _db.collection('payments').snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => PaymentModel.fromMap(doc.data())).toList());
  }

  Future<void> updatePayment(PaymentModel payment) async {
    await _db.collection('payments').doc(payment.id).update(payment.toMap());
  }

  Future<void> deletePayment(String id) async {
    await _db.collection('payments').doc(id).delete();
  }

  /// ------------------ HOSPITALS ------------------
  Future<void> addHospital(HospitalModel hospital) async {
    await _db.collection('hospitals').doc(hospital.id).set(hospital.toMap());
  }

  Stream<List<HospitalModel>> getHospitals() {
    return _db.collection('hospitals').snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => HospitalModel.fromMap(doc.data())).toList());
  }

  Future<void> updateHospital(HospitalModel hospital) async {
    await _db.collection('hospitals').doc(hospital.id).update(hospital.toMap());
  }

  Future<void> deleteHospital(String id) async {
    await _db.collection('hospitals').doc(id).delete();
  }
}
