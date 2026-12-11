/// Derleme sırasında verilen ortam değerleri.
///
/// Çalıştırma: `flutter run --dart-define-from-file=.env`
/// (VS Code'da `.vscode/launch.json` bunu otomatik ekler).
// ÖĞREN: String.fromEnvironment değeri ÇALIŞIRKEN değil DERLERKEN okur;
// `const` olabilmesi bundan. .env dosyası uygulamanın içine dosya olarak
// konmaz, yalnızca bu iki değer koda gömülür. Publishable key zaten
// istemcide durmak için tasarlandı; asıl koruma veri tabanındaki RLS.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Değerler eksikse anlaşılır bir hata ile durur.
  static void ensureConfigured() {
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      throw StateError(
        'Supabase ayarları eksik. Uygulamayı '
        '`flutter run --dart-define-from-file=.env` ile çalıştır '
        've app/.env dosyasının var olduğundan emin ol (.env.example\'a bak).',
      );
    }
  }
}
