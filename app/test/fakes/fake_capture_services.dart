import 'dart:typed_data';

import 'package:cat_catcher/data/repositories/sighting_repository.dart';
import 'package:cat_catcher/data/services/location_service.dart';
import 'package:cat_catcher/data/services/photo_service.dart';

class FakePhotoService implements PhotoService {
  /// `null` = kullanıcı vazgeçti.
  Uint8List? next = Uint8List.fromList([0xFF, 0xD8, 0xFF]);
  PhotoSource? lastSource;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    lastSource = source;
    return next;
  }
}

class FakeLocationService implements LocationService {
  LatLng position = (lat: 40.98712, lng: 29.02534);
  LocationFailure? failWith;
  int calls = 0;

  @override
  Future<LatLng> currentPosition() async {
    calls++;
    if (failWith case final f?) throw LocationFailureException(f);
    return position;
  }
}

class FakeSightingRepository implements SightingRepository {
  bool fail = false;
  Uint8List? uploadedPhoto;
  LatLng? uploadedPosition;

  @override
  Future<String> create({required Uint8List photoJpeg, required LatLng position}) async {
    if (fail) throw const SightingUploadException('test');
    uploadedPhoto = photoJpeg;
    uploadedPosition = position;
    return 'sighting-1';
  }
}
