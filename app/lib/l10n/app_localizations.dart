import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// Uygulama adı (çevrilmez).
  ///
  /// In tr, this message translates to:
  /// **'Cat Catcher'**
  String get appTitle;

  /// Giriş ekranındaki slogan.
  ///
  /// In tr, this message translates to:
  /// **'Kediyi değil, anı yakala.'**
  String get slogan;

  /// E-posta alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get authEmailLabel;

  /// Şifre alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get authPasswordLabel;

  /// Kullanıcı adı alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adı'**
  String get authUsernameLabel;

  /// Kullanıcı adı alanının ipucu metni.
  ///
  /// In tr, this message translates to:
  /// **'küçük harf, rakam ve _'**
  String get authUsernameHint;

  /// Giriş ekranının başlığı ve butonu.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get signInTitle;

  /// Kayıt ekranının başlığı ve butonu.
  ///
  /// In tr, this message translates to:
  /// **'Hesap oluştur'**
  String get signUpTitle;

  /// Giriş ekranından kayıt ekranına geçiş bağlantısı.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu? Kayıt ol'**
  String get signInNoAccount;

  /// Çıkış butonu.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get signOut;

  /// Kayıttan sonra doğrulama e-postası bilgisinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'E-postanı kontrol et'**
  String get signUpCheckEmailTitle;

  /// Kayıttan sonra gösterilen açıklama.
  ///
  /// In tr, this message translates to:
  /// **'{email} adresine bir doğrulama bağlantısı gönderdik. Bağlantıya tıkladıktan sonra giriş yapabilirsin.'**
  String signUpCheckEmailBody(String email);

  /// Doğrulama bilgisinden giriş ekranına dönüş butonu.
  ///
  /// In tr, this message translates to:
  /// **'Girişe dön'**
  String get signUpBackToSignIn;

  /// Geçici ana ekran metni.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yaptın. Kamera ve harita sonraki sprintlerde geliyor.'**
  String get homeSignedIn;

  /// E-posta biçimi hatalı.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi gir.'**
  String get errorEmailInvalid;

  /// Şifre kısa.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az 8 karakter olmalı.'**
  String get errorPasswordTooShort;

  /// Kullanıcı adı biçimi hatalı.
  ///
  /// In tr, this message translates to:
  /// **'3–20 karakter: küçük harf, rakam ya da _.'**
  String get errorUsernameInvalid;

  /// Kullanıcı adı kullanımda.
  ///
  /// In tr, this message translates to:
  /// **'Bu kullanıcı adı alınmış.'**
  String get errorUsernameTaken;

  /// Giriş bilgileri yanlış.
  ///
  /// In tr, this message translates to:
  /// **'E-posta ya da şifre hatalı.'**
  String get errorInvalidCredentials;

  /// E-posta doğrulanmamış.
  ///
  /// In tr, this message translates to:
  /// **'Önce e-postandaki doğrulama bağlantısına tıkla.'**
  String get errorEmailNotConfirmed;

  /// E-posta kullanımda.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-posta ile zaten bir hesap var.'**
  String get errorEmailInUse;

  /// Sunucu şifreyi zayıf buldu.
  ///
  /// In tr, this message translates to:
  /// **'Bu şifre çok zayıf, başka bir şifre dene.'**
  String get errorWeakPassword;

  /// Hız sınırı.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.'**
  String get errorRateLimited;

  /// Ağ hatası.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kurulamadı. İnternetini kontrol et.'**
  String get errorNetwork;

  /// Beklenmeyen hata.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti. Tekrar dene.'**
  String get errorUnknown;

  /// Ana ekrandaki fotoğraf akışını açan buton. 'Yakalamak' = fotoğrafla anı yakalamak.
  ///
  /// In tr, this message translates to:
  /// **'Kedi yakala'**
  String get homeCaptureButton;

  /// Fotoğraf ekranının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Kedi yakala'**
  String get captureTitle;

  /// Kamerayı açar.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf çek'**
  String get captureTakePhoto;

  /// Fotoğraf arşivinden seçer.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden seç'**
  String get capturePickFromGallery;

  /// Gizlilik açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraftaki konum bilgisi yüklemeden önce silinir. Tam konumun kimseye gösterilmez; haritada yalnızca bölge görünür.'**
  String get capturePrivacyNote;

  /// Durum metni.
  ///
  /// In tr, this message translates to:
  /// **'Konum alınıyor…'**
  String get captureLocating;

  /// Durum metni.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor…'**
  String get captureUploading;

  /// Yükleme başarılı.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf kaydedildi. Kedinin kim olduğunu bulma (eşleştirme) yakında burada.'**
  String get captureDone;

  /// Akışı baştan başlatır.
  ///
  /// In tr, this message translates to:
  /// **'Yeni fotoğraf'**
  String get captureAnother;

  /// Hata.
  ///
  /// In tr, this message translates to:
  /// **'Konum servisleri kapalı. Ayarlar\'dan açıp tekrar dene.'**
  String get captureErrorLocationOff;

  /// Hata.
  ///
  /// In tr, this message translates to:
  /// **'Görülmeyi kaydetmek için konum izni gerekiyor.'**
  String get captureErrorLocationDenied;

  /// Hata.
  ///
  /// In tr, this message translates to:
  /// **'Konum izni kapalı. Ayarlar > Cat Catcher > Konum bölümünden izin ver.'**
  String get captureErrorLocationDeniedForever;

  /// Hata.
  ///
  /// In tr, this message translates to:
  /// **'Konum bulunamadı. Açık bir alanda tekrar dene.'**
  String get captureErrorLocationUnavailable;

  /// Hata.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf yüklenemedi. İnternetini kontrol edip tekrar dene.'**
  String get captureErrorUpload;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
