import 'package:flutter/material.dart';
import 'package:flutter_firebase_project/App%20Screens/widget/completed_schedule2.dart';
import 'package:flutter_firebase_project/App%20Screens/schedule_provider.dart';
import 'package:flutter_firebase_project/App%20Screens/widget/upcoming_schedule2.dart';
import 'package:provider/provider.dart';

class ScheduleScreen2 extends StatefulWidget {
  const ScheduleScreen2({super.key});

  @override
  State<ScheduleScreen2> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen2> {
  int _buttonIndex = 0;

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context);

    final _scheduleWidgets = [
      UpcomingSchedule2(),
      CompletedAppointments2(), // ✅ now linked
      Container(), // Cancelled
    ];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                "Schedule",
                style: TextStyle(fontSize: 25,fontWeight: FontWeight.w500),
                
              ),
            ),
            const SizedBox(height: 20),
            _buildTabButtons(),
            const SizedBox(height: 30),
            _scheduleWidgets[_buttonIndex],
          ],
        ),
      ),
    );
  }

  Widget _buildTabButtons() {
    return Container(
      padding: const EdgeInsets.all(5),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _tabButton("Upcoming", 0),
          _tabButton("Completed", 1),
          _tabButton("Canceled", 2),
        ],
      ),
    );
  }

  Widget _tabButton(String text, int index) {
    return InkWell(
      onTap: () {
        setState(() {
          _buttonIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 25),
        decoration: BoxDecoration(
          color: _buttonIndex == index ? Colors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: _buttonIndex == index ? Colors.white : Colors.black38,
          ),
        ),
      ),
    );
  }
}
