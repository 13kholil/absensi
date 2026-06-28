import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:kantor_absensi/utils/app_constants.dart';

class DBService {
  static final DBService _instance = DBService._internal();
  static Database? _database;
  factory DBService() => _instance;
  DBService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE employees_local (
            id INTEGER PRIMARY KEY,
            nip TEXT UNIQUE,
            name TEXT,
            email TEXT,
            face_hash TEXT,
            profile_picture_url TEXT,
            is_admin INTEGER,
            token TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE attendance_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            employee_nip TEXT,
            timestamp TEXT,
            status TEXT,
            photo_hash TEXT,
            gps_lat REAL,
            gps_lng REAL,
            verification_status TEXT,
            synced_to_server INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  Future<int> insertEmployeeLocal(Map<String, dynamic> employee) async {
    final db = await database;
    return await db.insert('employees_local', employee);
  }

  Future<Map<String, dynamic>?> getEmployeeLocal(String nip) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'employees_local',
      where: 'nip = ?',
      whereArgs: [nip],
    );
    return maps.isNotEmpty ? maps.first : null;
  }

  Future<List<Map<String, dynamic>>> getAllEmployeesLocal() async {
    final db = await database;
    return await db.query('employees_local');
  }

  Future<int> updateEmployeeToken(String nip, String token) async {
    final db = await database;
    return await db.update(
      'employees_local',
      {'token': token},
      where: 'nip = ?',
      whereArgs: [nip],
    );
  }

  Future<int> insertAttendanceRecord(Map<String, dynamic> record) async {
    final db = await database;
    return await db.insert('attendance_records', record);
  }

  Future<List<Map<String, dynamic>>> getUnsyncedAttendanceRecords() async {
    final db = await database;
    return await db.query(
      'attendance_records',
      where: 'synced_to_server = ?',
      whereArgs: [0],
    );
  }

  Future<int> markAttendanceRecordAsSynced(int id) async {
    final db = await database;
    return await db.update(
      'attendance_records',
      {'synced_to_server': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}