import 'package:flutter/material.dart';

class AttendanceScreen extends StatelessWidget {
  final String status; // 'check_in' or 'check_out'

  const AttendanceScreen({Key? key, required this.status}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(status == 'check_in' ? 'Check In' : 'Check Out'),
      ),
      body: Center(
        child: Text('Attendance Screen - $status'),
      ),
    );
  }
}