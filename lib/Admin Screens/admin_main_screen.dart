import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/Admin%20Screens/admin_appoinmentdashbord.dart';
import 'package:flutter_firebase_project/Admin%20Screens/admin_appointment.dart';
import 'package:flutter_firebase_project/Admin%20Screens/admin_dashboard.dart';
import 'package:flutter_firebase_project/Admin%20Screens/admin_transactions_dashboard.dart';
import 'package:flutter_firebase_project/Admin%20Screens/usermanage.dart';
import 'package:flutter_firebase_project/admin_signup.dart';
import 'package:flutter_firebase_project/therapist_signup.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<AdminMainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final _screens = [
      AdminHomeScreen(
        onTabSelected: (index) {
          setState(() {
            _selectedIndex = index; // switch tab
          });
        },
      ),
      AdminAppointmentDashboard(),
      AdminTransactionsDashboard(),
      Usermanage(),
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.black26,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.calendar),
            label: "Appointments",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.money_sharp),
            label: "Transactions",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Users"),
        ],
      ),
    );
  }
}
