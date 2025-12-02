import 'package:flutter/material.dart';

class ScheduleProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _upcomingSchedules = [];

  List<Map<String, dynamic>> get upcomingSchedules => _upcomingSchedules;

  void addAppointment(Map<String, dynamic> appointment) {
    _upcomingSchedules.add(appointment);
    notifyListeners();
  }
}
