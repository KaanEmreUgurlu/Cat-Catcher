// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Cat Catcher';

  @override
  String get slogan => 'Kediyi değil, anı yakala.';

  @override
  String get authEmailLabel => 'E-posta';

  @override
  String get authPasswordLabel => 'Şifre';

  @override
  String get authUsernameLabel => 'Kullanıcı adı';

  @override
  String get authUsernameHint => 'küçük harf, rakam ve _';

  @override
  String get signInTitle => 'Giriş yap';

  @override
  String get signUpTitle => 'Hesap oluştur';

  @override
  String get signInNoAccount => 'Hesabın yok mu? Kayıt ol';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get signUpCheckEmailTitle => 'E-postanı kontrol et';

  @override
  String signUpCheckEmailBody(String email) {
    return '$email adresine bir doğrulama bağlantısı gönderdik. Bağlantıya tıkladıktan sonra giriş yapabilirsin.';
  }

  @override
  String get signUpBackToSignIn => 'Girişe dön';

  @override
  String get homeSignedIn =>
      'Giriş yaptın. Kamera ve harita sonraki sprintlerde geliyor.';

  @override
  String get errorEmailInvalid => 'Geçerli bir e-posta adresi gir.';

  @override
  String get errorPasswordTooShort => 'Şifre en az 8 karakter olmalı.';

  @override
  String get errorUsernameInvalid =>
      '3–20 karakter: küçük harf, rakam ya da _.';

  @override
  String get errorUsernameTaken => 'Bu kullanıcı adı alınmış.';

  @override
  String get errorInvalidCredentials => 'E-posta ya da şifre hatalı.';

  @override
  String get errorEmailNotConfirmed =>
      'Önce e-postandaki doğrulama bağlantısına tıkla.';

  @override
  String get errorEmailInUse => 'Bu e-posta ile zaten bir hesap var.';

  @override
  String get errorWeakPassword => 'Bu şifre çok zayıf, başka bir şifre dene.';

  @override
  String get errorRateLimited =>
      'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.';

  @override
  String get errorNetwork => 'Bağlantı kurulamadı. İnternetini kontrol et.';

  @override
  String get errorUnknown => 'Bir şeyler ters gitti. Tekrar dene.';

  @override
  String get homeCaptureButton => 'Kedi yakala';

  @override
  String get captureTitle => 'Kedi yakala';

  @override
  String get captureTakePhoto => 'Fotoğraf çek';

  @override
  String get capturePickFromGallery => 'Galeriden seç';

  @override
  String get capturePrivacyNote =>
      'Fotoğraftaki konum bilgisi yüklemeden önce silinir. Tam konumun kimseye gösterilmez; haritada yalnızca bölge görünür.';

  @override
  String get captureLocating => 'Konum alınıyor…';

  @override
  String get captureUploading => 'Yükleniyor…';

  @override
  String get captureDone =>
      'Fotoğraf kaydedildi. Kedinin kim olduğunu bulma (eşleştirme) yakında burada.';

  @override
  String get captureAnother => 'Yeni fotoğraf';

  @override
  String get captureErrorLocationOff =>
      'Konum servisleri kapalı. Ayarlar\'dan açıp tekrar dene.';

  @override
  String get captureErrorLocationDenied =>
      'Görülmeyi kaydetmek için konum izni gerekiyor.';

  @override
  String get captureErrorLocationDeniedForever =>
      'Konum izni kapalı. Ayarlar > Cat Catcher > Konum bölümünden izin ver.';

  @override
  String get captureErrorLocationUnavailable =>
      'Konum bulunamadı. Açık bir alanda tekrar dene.';

  @override
  String get captureErrorUpload =>
      'Fotoğraf yüklenemedi. İnternetini kontrol edip tekrar dene.';
}
