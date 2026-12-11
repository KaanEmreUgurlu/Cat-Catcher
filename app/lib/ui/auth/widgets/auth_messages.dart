import '../../../data/repositories/auth_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../view_models/auth_validators.dart';

/// Hata enum'larını kullanıcının dilindeki metne çevirir.
// ÖĞREN: Switch ifadesi enum'un TÜM değerlerini kapsamak zorunda
// (exhaustive). AuthFailure'a yeni bir değer eklersek derleyici burayı
// hata olarak işaretler; çevirisi unutulmuş hata mesajı kalmaz.
extension AuthMessages on AppLocalizations {
  String authFailure(AuthFailure failure) => switch (failure) {
        AuthFailure.invalidCredentials => errorInvalidCredentials,
        AuthFailure.emailNotConfirmed => errorEmailNotConfirmed,
        AuthFailure.emailInUse => errorEmailInUse,
        AuthFailure.usernameTaken => errorUsernameTaken,
        AuthFailure.weakPassword => errorWeakPassword,
        AuthFailure.rateLimited => errorRateLimited,
        AuthFailure.network => errorNetwork,
        AuthFailure.unknown => errorUnknown,
      };

  String? fieldError(FieldError? error) => switch (error) {
        null => null,
        FieldError.emailInvalid => errorEmailInvalid,
        FieldError.passwordTooShort => errorPasswordTooShort,
        FieldError.usernameInvalid => errorUsernameInvalid,
        FieldError.usernameTaken => errorUsernameTaken,
      };
}
