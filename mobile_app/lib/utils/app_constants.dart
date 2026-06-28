class AppConstants {
  // API
  static const String baseUrl = 'http://localhost:3000/api';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Database
  static const String dbName = 'attendance_local.db';
  static const int dbVersion = 1;

  // Uniform Rules
  static const Map<int, String> uniformRules = {
    1: 'kakhy',    // Monday
    2: 'kakhy',    // Tuesday
    3: 'putih-hitam', // Wednesday
    4: 'batik',    // Thursday
    5: 'olahraga', // Friday
  };

  // Geofencing
  static const double officeLat = -6.2000;
  static const double officeLng = 106.8166;
  static const double geofenceRadius = 50.0; // meters
}