/// Form alanı hataları. Metne çevirme işi arayüzde (l10n) yapılır;
/// ViewModel dil bilmez, bu yüzden test edilmesi kolaydır.
enum FieldError { emailInvalid, passwordTooShort, usernameInvalid, usernameTaken }

abstract final class AuthValidators {
  static const minPasswordLength = 8;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  // ÖĞREN: Veri tabanındaki check kısıtıyla (profiles.username) AYNI kural.
  // İstemci kontrolü kullanıcıya hızlı geri bildirim içindir; asıl koruma
  // veri tabanında. İkisi ayrışırsa kullanıcı anlamsız hata alır.
  static final _username = RegExp(r'^[a-z0-9_]{3,20}$');

  static FieldError? email(String value) =>
      _email.hasMatch(value) ? null : FieldError.emailInvalid;

  static FieldError? password(String value) =>
      value.length >= minPasswordLength ? null : FieldError.passwordTooShort;

  static FieldError? username(String value) =>
      _username.hasMatch(value) ? null : FieldError.usernameInvalid;
}
