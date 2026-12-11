/// Kimlik doğrulama sözleşmesi.
///
/// Arayüz (ekranlar, ViewModel'ler) yalnızca bu soyut sınıfı tanır;
/// Supabase'i doğrudan bilmez.
// ÖĞREN: `abstract interface class` = C#'taki `interface`. Gerçek uygulamada
// SupabaseAuthRepository, testlerde FakeAuthRepository kullanılır. ViewModel
// testleri bu sayede internet ve gerçek hesap olmadan çalışır.
// (Eşleştirme servisi için ileride aynı kalıp: MatchingService.)
abstract interface class AuthRepository {
  /// Şu an oturum açık mı?
  bool get isSignedIn;

  /// Oturum açılınca `true`, kapanınca `false` yayınlar.
  Stream<bool> get signedInChanges;

  /// Hata durumunda [AuthFailureException] fırlatır.
  Future<void> signIn({required String email, required String password});

  /// Hata durumunda [AuthFailureException] fırlatır.
  Future<SignUpResult> signUp({
    required String email,
    required String password,
    required String username,
  });

  /// Kullanıcı adı boşta mı? Kayıttan önce sorulur.
  Future<bool> isUsernameAvailable(String username);

  Future<void> signOut();
}

enum SignUpResult {
  /// Oturum hemen açıldı (e-posta doğrulaması kapalıysa).
  signedIn,

  /// Doğrulama e-postası gönderildi; kullanıcı bağlantıya tıklamalı.
  needsEmailConfirmation,
}

/// Uygulamanın anladığı hata türleri. Supabase'in hata kodları
/// repository içinde bunlara çevrilir; arayüz Supabase kodlarını görmez.
enum AuthFailure {
  invalidCredentials,
  emailNotConfirmed,
  emailInUse,
  usernameTaken,
  weakPassword,
  rateLimited,
  network,
  unknown,
}

class AuthFailureException implements Exception {
  const AuthFailureException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthFailureException($failure)';
}
