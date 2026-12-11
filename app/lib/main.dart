import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'data/repositories/sighting_repository.dart';
import 'data/repositories/supabase_auth_repository.dart';
import 'data/services/location_service.dart';
import 'data/services/photo_service.dart';

Future<void> main() async {
  // ÖĞREN: runApp'ten önce eklenti (plugin) kullanacaksak Flutter motorunu
  // elle başlatmak gerekir. Supabase oturumu cihazda saklamak için
  // eklenti kullanıyor.
  WidgetsFlutterBinding.ensureInitialized();

  Env.ensureConfigured();
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabasePublishableKey,
  );

  final client = Supabase.instance.client;
  runApp(
    CatCatcherApp(
      authRepository: SupabaseAuthRepository(client),
      sightingRepository: SupabaseSightingRepository(client),
      photoService: DevicePhotoService(),
      locationService: DeviceLocationService(),
    ),
  );
}
