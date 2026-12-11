import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_repository.dart';

/// [AuthRepository]'nin Supabase ile çalışan hâli.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  /// E-postadaki doğrulama bağlantısının açacağı adres (deep link).
  // ÖĞREN: Bu adres üç yerde AYNI olmalı: burada, AndroidManifest.xml'deki
  // intent-filter'da ve ios/Runner/Info.plist'teki CFBundleURLSchemes'te.
  // Ayrıca Supabase Dashboard'da "Redirect URLs" listesinde olmalı; yoksa
  // Supabase güvenlik gereği bu adrese yönlendirmez, site adresine gönderir.
  // Bağlantı uygulamayı açınca supabase_flutter adresteki kodu otomatik
  // oturuma çevirir; AuthGate de ana ekrana geçer.
  static const emailRedirectUrl = 'com.kaan.catcatcher://login-callback';

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  bool get isSignedIn => _auth.currentSession != null;

  // ÖĞREN: Stream = zaman içinde gelen olaylar dizisi (C#'taki IObservable /
  // IAsyncEnumerable). onAuthStateChange her oturum olayını yayınlar;
  // biz yalnızca "oturum var mı?" bilgisine çeviriyoruz. distinct() art arda
  // gelen aynı değerleri eler (ör. token yenilenmesi ekranı yeniden kurmasın).
  @override
  Stream<bool> get signedInChanges =>
      _auth.onAuthStateChange.map((state) => state.session != null).distinct();

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      throw AuthFailureException(_mapAuthException(e));
    }
  }

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final response = await _auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: emailRedirectUrl,
        // ÖĞREN: Bu `data` user_metadata olarak kaydedilir; veri tabanındaki
        // handle_new_user tetikleyicisi buradan okuyup profili oluşturur.
        // Kullanıcı bunu sonradan değiştirebildiği için yetki kararlarında
        // ASLA kullanılmaz; yalnızca ilk profil bilgisini taşır.
        data: {'username': username},
      );
      return response.session != null
          ? SignUpResult.signedIn
          : SignUpResult.needsEmailConfirmation;
    } on AuthException catch (e) {
      // Tetikleyici başarısız olursa (en olası neden: kullanıcı adı aynı anda
      // başkası tarafından alındı) Supabase genel bir "unexpected_failure"
      // döndürür.
      if (e.code == 'unexpected_failure') {
        throw const AuthFailureException(AuthFailure.usernameTaken);
      }
      throw AuthFailureException(_mapAuthException(e));
    }
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    try {
      return await _client.rpc<bool>(
        'is_username_available',
        params: {'p_username': username},
      );
    } on PostgrestException {
      throw const AuthFailureException(AuthFailure.unknown);
    } on Exception {
      throw const AuthFailureException(AuthFailure.network);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  // ÖĞREN: Switch ifadesi (Dart 3): C#'taki `switch` expression'ın aynısı.
  // Supabase'in metin hata kodlarını kendi enum'umuza çeviriyoruz.
  AuthFailure _mapAuthException(AuthException e) {
    if (e is AuthRetryableFetchException) return AuthFailure.network;
    if (e is AuthWeakPasswordException) return AuthFailure.weakPassword;
    return switch (e.code) {
      'invalid_credentials' => AuthFailure.invalidCredentials,
      'email_not_confirmed' => AuthFailure.emailNotConfirmed,
      'user_already_exists' || 'email_exists' => AuthFailure.emailInUse,
      'weak_password' => AuthFailure.weakPassword,
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => AuthFailure.rateLimited,
      _ => AuthFailure.unknown,
    };
  }
}
