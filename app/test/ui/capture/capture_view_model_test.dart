import 'package:cat_catcher/data/services/location_service.dart';
import 'package:cat_catcher/data/services/photo_service.dart';
import 'package:cat_catcher/ui/capture/view_models/capture_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_capture_services.dart';

void main() {
  late FakePhotoService photos;
  late FakeLocationService location;
  late FakeSightingRepository sightings;
  late CaptureViewModel vm;

  setUp(() {
    photos = FakePhotoService();
    location = FakeLocationService();
    sightings = FakeSightingRepository();
    vm = CaptureViewModel(
      photoService: photos,
      locationService: location,
      sightingRepository: sightings,
    );
  });

  test('başarılı akış: fotoğraf ve konum yüklenir, adım done olur', () async {
    await vm.capture(PhotoSource.camera);

    expect(vm.step, CaptureStep.done);
    expect(vm.sightingId, 'sighting-1');
    expect(sightings.uploadedPhoto, photos.next);
    expect(sightings.uploadedPosition, location.position);
    expect(photos.lastSource, PhotoSource.camera);
  });

  test('kullanıcı vazgeçerse başa döner ve konum hiç istenmez', () async {
    photos.next = null;

    await vm.capture(PhotoSource.gallery);

    expect(vm.step, CaptureStep.idle);
    expect(vm.failure, isNull);
    expect(location.calls, 0);
  });

  test('konum izni kalıcı reddedildiyse yükleme yapılmaz', () async {
    location.failWith = LocationFailure.permissionDeniedForever;

    await vm.capture(PhotoSource.camera);

    expect(vm.step, CaptureStep.failed);
    expect(vm.failure, CaptureFailure.locationDeniedForever);
    expect(sightings.uploadedPhoto, isNull);
  });

  test('yükleme hatası failed + upload olarak görünür', () async {
    sightings.fail = true;

    await vm.capture(PhotoSource.camera);

    expect(vm.step, CaptureStep.failed);
    expect(vm.failure, CaptureFailure.upload);
  });

  test('adımlar sırayla bildirilir', () async {
    final steps = <CaptureStep>[];
    vm.addListener(() => steps.add(vm.step));

    await vm.capture(PhotoSource.camera);

    expect(steps, [
      CaptureStep.picking,
      CaptureStep.locating,
      CaptureStep.uploading,
      CaptureStep.done,
    ]);
  });

  test('reset her şeyi temizler', () async {
    sightings.fail = true;
    await vm.capture(PhotoSource.camera);

    vm.reset();

    expect(vm.step, CaptureStep.idle);
    expect(vm.failure, isNull);
    expect(vm.photo, isNull);
  });
}
