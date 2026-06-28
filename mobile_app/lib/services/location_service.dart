import 'package:geolocator/geolocator.dart';
import 'package:kantor_absensi/utils/app_constants.dart';

class LocationService {
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan lokasi tidak aktif');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak secara permanen');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.bestForNavigation,
    );
  }

  Future<bool> isWithinOfficeLocation(Position position) async {
    final distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      AppConstants.officeLat,
      AppConstants.officeLng,
    );

    return distance <= AppConstants.geofenceRadius;
  }
}