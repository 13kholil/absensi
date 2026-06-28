import 'package:flutter/material.dart';
import 'package:kantor_absensi/screens/auth/login_screen.dart';
import 'package:kantor_absensi/screens/auth/reset_password_screen.dart';
import 'package:kantor_absensi/screens/home/home_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Absensi Kantor',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
        '/reset-password': (context) => ResetPasswordScreen(),
      },
    );
  }
}