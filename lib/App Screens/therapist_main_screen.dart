import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Screens/messages_screen.dart';
import 'package:flutter_firebase_project/App%20Screens/schedulescreen2.dart';
import 'package:flutter_firebase_project/App%20Screens/therapist_dashboard.dart';
import 'package:flutter_firebase_project/App%20Screens/therapist_settings_screen.dart';

class TherapistMainScreen extends StatefulWidget {
  const TherapistMainScreen({super.key});

  @override
  State<TherapistMainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<TherapistMainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Pass the onTabSelected callback to the dashboard
    final _screens = [
      TherapistHomeScreen(
        onTabSelected: (index) {
          setState(() {
            _selectedIndex = index; // switch tab
          });
        },
      ),
      MessagesScreen(),
      ScheduleScreen2(),
      TherapistSettingsScreen(),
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
            icon: Icon(CupertinoIcons.chat_bubble_text_fill),
            label: "Therapy",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: "Schedule",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Setting"),
        ],
      ),
    );
  }
}
