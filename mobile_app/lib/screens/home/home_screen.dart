import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kantor_absensi/services/db_service.dart';
import 'package:kantor_absensi/services/sync_service.dart';
import 'package:kantor_absensi/screens/attendance/attendance_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _employee;
  bool _isLoading = true;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _loadEmployeeData();
  }

  Future<void> _loadEmployeeData() async {
    final prefs = await SharedPreferences.getInstance();
    final nip = prefs.getString('logged_in_nip') ?? '';

    final dbService = DBService();
    final employee = await dbService.getEmployeeLocal(nip);

    setState(() {
      _employee = employee;
      _isLoading = false;
    });
  }

  Future<void> _navigateToAttendance(String status) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AttendanceScreen(status: status),
      ),
    );

    if (result == true) {
      // Refresh data if attendance was successful
      _loadEmployeeData();
    }
  }

  Future<void> _syncData() async {
    setState(() {
      _isSyncing = true;
    });

    try {
      final syncService = SyncService();
      await syncService.syncUnsyncedAttendanceRecords();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sinkronisasi data absensi berhasil')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyinkronkan data: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isSyncing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Aplikasi Absensi'),
        actions: [
          IconButton(
            icon: Icon(Icons.sync),
            onPressed: _isSyncing ? null : _syncData,
            tooltip: 'Sinkronisasi Data',
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('logged_in_nip');
              Navigator.pushReplacementNamed(context, '/login');
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: _employee?['profile_picture_url'] != null
                          ? NetworkImage(_employee!['profile_picture_url'])
                          : null,
                      child: _employee?['profile_picture_url'] == null
                          ? Icon(Icons.person, size: 40)
                          : null,
                    ),
                    SizedBox(height: 16),
                    Text(
                      _employee?['name'] ?? 'Nama Karyawan',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'NIP: ${_employee?['nip'] ?? 'N/A'}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Status: Belum Check In Hari Ini',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _navigateToAttendance('check_in'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text('Check In'),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _navigateToAttendance('check_out'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.red,
              ),
              child: Text('Check Out'),
            ),
          ],
        ),
      ),
    );
  }
}