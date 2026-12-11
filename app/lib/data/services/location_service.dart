import 'package:geolocator/geolocator.dart';

/// Enlem/boylam çifti. Dart record'u: C#'taki `(double Lat, double Lng)`.
typedef LatLng = ({double lat, double lng});

enum LocationFailure { serviceDisabled, permissionDenied, permissionDeniedForever, unavailable }

class LocationFailureException implements Exception {
  const LocationFailureException(this.failure);
  final LocationFailure failure;

  @override
  String toString() => 'LocationFailureException($failure)';
}

abstract interface class LocationService {
  /// Hata durumunda [LocationFailureException] fırlatır.
  Future<LatLng> currentPosition();
}

class DeviceLocationService implements LocationService {
  @override
  Future<LatLng> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailureException(LocationFailure.serviceDisabled);
    }

    // ÖĞREN: İzin önce sorulur, reddedilirse bir kez daha istenir.
    // "deniedForever" olunca uygulama artık soramaz; kullanıcıyı Ayarlar'a
    // yönlendirmek gerekir (ekran bunu söyleyecek).
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailureException(LocationFailure.permissionDeniedForever);
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailureException(LocationFailure.permissionDenied);
    }

    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (lat: p.latitude, lng: p.longitude);
    } on Exception {
      throw const LocationFailureException(LocationFailure.unavailable);
    }
  }
}
