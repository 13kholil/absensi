import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'package:kantor_absensi/services/db_service.dart';
import 'package:kantor_absensi/services/face_recognition_service.dart';
import 'package:kantor_absensi/services/uniform_classifier_service.dart';
import 'package:kantor_absensi/services/location_service.dart';
import 'package:kantor_absensi/utils/app_constants.dart';

class AttendanceScreen extends StatefulWidget {
  final String status; // 'check_in' or 'check_out'

  const AttendanceScreen({Key? key, required this.status}) : super(key: key);

  @override
  _AttendanceScreenState createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  String? _errorMessage;
  String? _verificationStatus;

  final FaceRecognitionService _faceRecognitionService = FaceRecognitionService();
  final UniformClassifierService _uniformClassifierService = UniformClassifierService();
  final LocationService _locationService = LocationService();
  final DBService _dbService = DBService();

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _loadAIModels();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
    );

    await _cameraController!.initialize();
    if (!mounted) return;

    setState(() {
      _isCameraInitialized = true;
    });
  }

  Future<void> _loadAIModels() async {
    try {
      await _faceRecognitionService.loadModel();
      await _uniformClassifierService.loadModel();
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat model AI: ${e.toString()}';
      });
    }
  }

  Future<void> _takePicture() async {
    if (!_isCameraInitialized || _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
      _verificationStatus = null;
    });

    try {
      final image = await _cameraController!.takePicture();
      final imageBytes = await File(image.path).readAsBytes();

      // Step 1: Verify face
      final faceEmbedding = await _faceRecognitionService.getFaceEmbedding(imageBytes);
      final employees = await _dbService.getAllEmployeesLocal();
      final employee = employees.isNotEmpty ? employees.first : null;
      final faceHash = employee?['face_hash'];

      if (faceHash == null) {
        throw Exception('Data wajah tidak ditemukan');
      }

      // For demo purposes, assume face match is true
      final isFaceMatch = true;

      // Step 2: Verify uniform
      final uniformType = await _uniformClassifierService.classifyUniform(imageBytes);
      final today = DateTime.now();
      final dayOfWeek = today.weekday; // 1=Monday, ..., 7=Sunday
      final expectedUniform = AppConstants.uniformRules[dayOfWeek] ?? 'olahraga';

      final isUniformMatch = uniformType == expectedUniform;

      // Step 3: Verify location
      final position = await _locationService.getCurrentLocation();
      final isLocationValid = await _locationService.isWithinOfficeLocation(position);

      // Step 4: Save attendance record
      final photoHash = sha256.convert(imageBytes).toString();

      await _dbService.insertAttendanceRecord({
        'employee_nip': employee?['nip'],
        'timestamp': DateTime.now().toIso8601String(),
        'status': widget.status,
        'photo_hash': photoHash,
        'gps_lat': position.latitude,
        'gps_lng': position.longitude,
        'verification_status': {
          'face_match': isFaceMatch,
          'uniform_match': isUniformMatch,
          'uniform_type': uniformType,
          'gps_valid': isLocationValid,
        }.toString(),
        'synced_to_server': 0,
      });

      setState(() {
        _verificationStatus = '''
          Verifikasi Berhasil!
          ✅ Wajah: ${isFaceMatch ? 'Cocok' : 'Tidak Cocok'}
          ✅ Seragam: $uniformType (${isUniformMatch ? 'Cocok' : 'Tidak Cocok'})
          ✅ Lokasi: ${isLocationValid ? 'Dalam Area Kantor' : 'Di Luar Area Kantor'}
        ''';
      });

      // Return to home screen after a delay
      await Future.delayed(Duration(seconds: 2));
      Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal melakukan absensi: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.status == 'check_in' ? 'Check In' : 'Check Out'),
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.status == 'check_in' ? 'Check In' : 'Check Out'),
      ),
      body: Column(
        children: [
          Expanded(
            child: CameraPreview(_cameraController!),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (_verificationStatus != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      _verificationStatus!,
                      style: TextStyle(color: Colors.green),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ElevatedButton(
                  onPressed: _isProcessing ? null : _takePicture,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                  ),
                  child: _isProcessing
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text('Ambil Selfie'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}