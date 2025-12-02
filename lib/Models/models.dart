import 'package:cloud_firestore/cloud_firestore.dart';

/// ---------------------- USER MODEL ----------------------
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // client | admin | hospital_staff
  final String? phone;
  final String? hospitalId;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.hospitalId,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        uid: map['uid'],
        name: map['name'],
        email: map['email'],
        role: map['role'],
        phone: map['phone'],
        hospitalId: map['hospitalId'],
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'role': role,
        'phone': phone,
        'hospitalId': hospitalId,
      };
}

/// ---------------------- THERAPIST MODEL ----------------------
class TherapistModel {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String hospitalId;
  final String specialty;
  final String? profilePictureUrl;
  final List<Map<String, dynamic>> availability; // date, startTime, endTime

  TherapistModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    required this.hospitalId,
    required this.specialty,
    this.profilePictureUrl,
    required this.availability,
  });

  factory TherapistModel.fromMap(Map<String, dynamic> map) => TherapistModel(
        uid: map['uid'],
        name: map['name'],
        email: map['email'],
        phone: map['phone'],
        hospitalId: map['hospitalId'],
        specialty: map['specialty'],
        profilePictureUrl: map['profilePictureUrl'],
        availability: List<Map<String, dynamic>>.from(map['availability'] ?? []),
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'hospitalId': hospitalId,
        'specialty': specialty,
        'profilePictureUrl': profilePictureUrl,
        'availability': availability,
      };
}

/// ---------------------- SERVICE MODEL ----------------------
class ServiceModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final String hospitalId;

  ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.hospitalId,
  });

  factory ServiceModel.fromMap(Map<String, dynamic> map) => ServiceModel(
        id: map['id'],
        name: map['name'],
        description: map['description'],
        price: map['price'],
        durationMinutes: map['durationMinutes'],
        hospitalId: map['hospitalId'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'durationMinutes': durationMinutes,
        'hospitalId': hospitalId,
      };
}

/// ---------------------- APPOINTMENT MODEL ----------------------
class AppointmentModel {
  final String id;
  final String clientId;
  final String therapistId;
  final String serviceId;
  final Timestamp appointmentDate;
  final String status; // pending | confirmed | completed | cancelled
  final Timestamp createdAt;

  AppointmentModel({
    required this.id,
    required this.clientId,
    required this.therapistId,
    required this.serviceId,
    required this.appointmentDate,
    required this.status,
    required this.createdAt,
  });

  factory AppointmentModel.fromMap(Map<String, dynamic> map) => AppointmentModel(
        id: map['id'],
        clientId: map['clientId'],
        therapistId: map['therapistId'],
        serviceId: map['serviceId'],
        appointmentDate: map['appointmentDate'],
        status: map['status'],
        createdAt: map['createdAt'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'clientId': clientId,
        'therapistId': therapistId,
        'serviceId': serviceId,
        'appointmentDate': appointmentDate,
        'status': status,
        'createdAt': createdAt,
      };
}

/// ---------------------- PAYMENT MODEL ----------------------
class PaymentModel {
  final String id;
  final String appointmentId;
  final double amount;
  final String status; // pending | completed | failed
  final String method; // paychangu | flutterwave
  final Timestamp? paidAt;

  PaymentModel({
    required this.id,
    required this.appointmentId,
    required this.amount,
    required this.status,
    required this.method,
    this.paidAt,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map) => PaymentModel(
        id: map['id'],
        appointmentId: map['appointmentId'],
        amount: map['amount'],
        status: map['status'],
        method: map['method'],
        paidAt: map['paidAt'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'appointmentId': appointmentId,
        'amount': amount,
        'status': status,
        'method': method,
        'paidAt': paidAt,
      };
}

/// ---------------------- HOSPITAL MODEL ----------------------
class HospitalModel {
  final String id;
  final String name;
  final String location;
  final String phone;

  HospitalModel({
    required this.id,
    required this.name,
    required this.location,
    required this.phone,
  });

  factory HospitalModel.fromMap(Map<String, dynamic> map) => HospitalModel(
        id: map['id'],
        name: map['name'],
        location: map['location'],
        phone: map['phone'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'location': location,
        'phone': phone,
      };
}
