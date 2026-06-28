import 'package:kantor_absensi/services/api_service.dart';
import 'package:kantor_absensi/services/db_service.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  final ApiService _apiService = ApiService();
  final DBService _dbService = DBService();

  factory SyncService() => _instance;
  SyncService._internal();

  Future<void> syncUnsyncedAttendanceRecords() async {
    try {
      final unsyncedRecords = await _dbService.getUnsyncedAttendanceRecords();
      
      for (final record in unsyncedRecords) {
        try {
          await _apiService.syncAttendanceRecord(record);
          await _dbService.markAttendanceRecordAsSynced(record['id']);
        } catch (e) {
          print('Gagal menyinkronkan record ${record['id']}: $e');
          // Lanjutkan dengan record berikutnya
        }
      }
    } catch (e) {
      print('Gagal mengambil data absensi yang belum disinkronkan: $e');
    }
  }
}
