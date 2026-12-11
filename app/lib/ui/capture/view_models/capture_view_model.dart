import 'package:flutter/foundation.dart';

import '../../../data/repositories/sighting_repository.dart';
import '../../../data/services/location_service.dart';
import '../../../data/services/photo_service.dart';

/// Akışın hangi adımında olduğumuz.
// ÖĞREN: Birden çok bool (isLoading, isUploading, hasError...) yerine TEK bir
// enum. Böylece "hem yükleniyor hem hata" gibi imkânsız durumlar
// yazılamaz. C#'taki bir state machine'in en basit hâli.
enum CaptureStep { idle, picking, locating, uploading, done, failed }

enum CaptureFailure { locationOff, locationDenied, locationDeniedForever, locationUnavailable, upload }

/// "Kedi yakala" akışı: fotoğraf → konum → yükleme.
class CaptureViewModel extends ChangeNotifier {
  CaptureViewModel({
    required this._photoService,
    required this._locationService,
    required this._sightingRepository,
  });

  final PhotoService _photoService;
  final LocationService _locationService;
  final SightingRepository _sightingRepository;

  CaptureStep _step = CaptureStep.idle;
  CaptureFailure? _failure;
  Uint8List? _photo;
  String? _sightingId;
  bool _disposed = false;

  CaptureStep get step => _step;
  CaptureFailure? get failure => _failure;

  /// Temizlenmiş (EXIF'siz) fotoğraf; ekranda önizleme için.
  Uint8List? get photo => _photo;
  String? get sightingId => _sightingId;
  bool get isBusy =>
      _step == CaptureStep.picking || _step == CaptureStep.locating || _step == CaptureStep.uploading;

  Future<void> capture(PhotoSource source) async {
    if (isBusy) return;

    _failure = null;
    _set(CaptureStep.picking);
    final photo = await _photoService.pick(source);
    if (photo == null) {
      // Kullanıcı vazgeçti: hata değil, başa dön.
      _set(CaptureStep.idle);
      return;
    }
    _photo = photo;

    // ÖĞREN: Konum, fotoğraf seçildikten SONRA alınır. Sırayı tersine
    // çevirseydik kullanıcı vazgeçse bile konum izni sorulur ve GPS boşuna
    // çalışırdı. Not: Galeriden seçilen eski bir fotoğrafta bu, çekildiği
    // yer değil ŞU ANKİ konumdur; test aşamasında kabul ediyoruz.
    _set(CaptureStep.locating);
    final LatLng position;
    try {
      position = await _locationService.currentPosition();
    } on LocationFailureException catch (e) {
      _failure = switch (e.failure) {
        LocationFailure.serviceDisabled => CaptureFailure.locationOff,
        LocationFailure.permissionDenied => CaptureFailure.locationDenied,
        LocationFailure.permissionDeniedForever => CaptureFailure.locationDeniedForever,
        LocationFailure.unavailable => CaptureFailure.locationUnavailable,
      };
      _set(CaptureStep.failed);
      return;
    }

    _set(CaptureStep.uploading);
    try {
      _sightingId = await _sightingRepository.create(photoJpeg: photo, position: position);
      _set(CaptureStep.done);
    } on SightingUploadException {
      _failure = CaptureFailure.upload;
      _set(CaptureStep.failed);
    }
  }

  /// Sonuç ya da hata ekranından yeni bir fotoğraf için başa dön.
  void reset() {
    _photo = null;
    _sightingId = null;
    _failure = null;
    _set(CaptureStep.idle);
  }

  void _set(CaptureStep step) {
    _step = step;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
