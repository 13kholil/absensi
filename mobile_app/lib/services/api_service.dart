import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kantor_absensi/utils/app_constants.dart';
import 'package:kantor_absensi/models/employee.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Future<Map<String, dynamic>> login(String nip, String password) async {
    final url = Uri.parse('${AppConstants.baseUrl}/auth/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'nip': nip, 'password': password}),
    ).timeout(AppConstants.apiTimeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Login gagal: ${response.body}');
    }
  }

  Future<Employee> getEmployeeProfile(String token) async {
    final url = Uri.parse('${AppConstants.baseUrl}/employees/me');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(AppConstants.apiTimeout);

    if (response.statusCode == 200) {
      return Employee.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal mengambil profil karyawan: ${response.body}');
    }
  }

  Future<Map<String, dynamic>?> getWorkingHours(int dayOfWeek) async {
    final url = Uri.parse('${AppConstants.baseUrl}/settings/working-hours/$dayOfWeek');
    final response = await http.get(url).timeout(AppConstants.apiTimeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal mengambil jam kerja: ${response.body}');
    }
  }

  Future<void> resetPassword(String email) async {
    final url = Uri.parse('${AppConstants.baseUrl}/auth/reset-password');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    ).timeout(AppConstants.apiTimeout);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengirim link reset sandi: ${response.body}');
    }
  }

  Future<void> syncAttendanceRecord(Map<String, dynamic> record) async {
    final url = Uri.parse('${AppConstants.baseUrl}/attendance');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(record),
    ).timeout(AppConstants.apiTimeout);

    if (response.statusCode != 200) {
      throw Exception('Gagal menyinkronkan data absensi: ${response.body}');
    }
  }
}