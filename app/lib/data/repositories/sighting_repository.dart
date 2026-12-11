import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../services/location_service.dart';

/// Görülme (fotoğraf + konum) kaydı.
abstract interface class SightingRepository {
  /// Fotoğrafı yükler ve görülme kaydını açar; görülmenin id'sini döndürür.
  /// [photoJpeg] EXIF'i silinmiş olmalı (bkz. PhotoService).
  /// Hata durumunda [SightingUploadException] fırlatır.
  Future<String> create({required Uint8List photoJpeg, required LatLng position});
}

class SightingUploadException implements Exception {
  const SightingUploadException(this.cause);
  final Object cause;

  @override
  String toString() => 'SightingUploadException($cause)';
}

class SupabaseSightingRepository implements SightingRepository {
  SupabaseSightingRepository(this._client, {this._uuid = const Uuid()});

  final SupabaseClient _client;
  final Uuid _uuid;

  static const bucket = 'sightings';

  @override
  Future<String> create({required Uint8List photoJpeg, required LatLng position}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const SightingUploadException('Oturum yok');

    // ÖĞREN: Yol kuralı <kullanıcı_id>/<rastgele_id>.jpg. Storage politikası
    // ilk klasörün auth.uid() olmasını şart koşuyor (migration 6); başka
    // bir klasöre yüklemeye çalışmak sunucuda reddedilir.
    final path = '$userId/${_uuid.v4()}.jpg';
    final storage = _client.storage.from(bucket);

    try {
      await storage.uploadBinary(
        path,
        photoJpeg,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );
    } on Exception catch (e) {
      throw SightingUploadException(e);
    }

    try {
      // ÖĞREN: Konum yalnızca bu RPC'ye gider ve veri tabanında private
      // şemaya yazılır. Dönüşte yalnızca id gelir (gizlilik kuralı 1).
      return await _client.rpc<String>(
        'create_sighting',
        params: {
          'p_photo_path': path,
          'p_lat': position.lat,
          'p_lng': position.lng,
        },
      );
    } on Exception catch (e) {
      // Kayıt açılamadıysa yüklenen fotoğraf sahipsiz kalmasın.
      await storage.remove([path]).catchError((_) => <FileObject>[]);
      throw SightingUploadException(e);
    }
  }
}
