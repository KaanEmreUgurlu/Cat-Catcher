import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

enum PhotoSource { camera, gallery }

/// Fotoğraf çeker ya da seçer ve YÜKLEMEYE HAZIR (temizlenmiş) bayt döndürür.
// ÖĞREN: Gizlilik kuralı 2 (EXIF silinir) burada, TEK yerde uygulanıyor.
// Arayüz ham dosyayı hiç görmüyor; elindeki her bayt zaten temizlenmiş.
// "Kural tek bir kapıdan geçsin" tasarımı: başka bir ekran fotoğraf
// yüklemek isterse de bu servisi kullanmak zorunda.
abstract interface class PhotoService {
  /// Kullanıcı vazgeçerse `null`.
  Future<Uint8List?> pick(PhotoSource source);
}

class DevicePhotoService implements PhotoService {
  DevicePhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Uzun kenar en fazla bu kadar piksel. Model 224 px ile çalışıyor; galeri
  /// görünümü için 1600 px fazlasıyla yeterli ve dosya ~300–600 KB oluyor.
  static const _maxSide = 1600;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera ? ImageSource.camera : ImageSource.gallery,
      // iOS'ta tüm fotoğraf arşivine erişim izni istemeden seçim yapar.
      requestFullMetadata: false,
    );
    if (file == null) return null;

    // ÖĞREN: Fotoğraf yeniden JPEG olarak kodlanır. keepExif: false ile
    // EXIF (GPS koordinatı, cihaz modeli, çekim saati) yeni dosyaya
    // KOPYALANMAZ. Varsayılan zaten false; yine de açıkça yazıyoruz ki biri
    // ileride "true" yapmaya kalkarsa bunun bir gizlilik kuralı olduğunu görsün.
    // autoCorrectionAngle: EXIF'teki yön bilgisi silinmeden önce pikselleri
    // doğru yöne çevirir; yoksa fotoğraf yan dönmüş görünürdü.
    return FlutterImageCompress.compressWithFile(
      file.path,
      minWidth: _maxSide,
      minHeight: _maxSide,
      quality: 85,
      format: CompressFormat.jpeg,
      keepExif: false,
      autoCorrectionAngle: true,
    );
  }
}
