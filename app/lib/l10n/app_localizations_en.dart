// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Cat Catcher';

  @override
  String get slogan => 'Catch the moment, not the cat.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authUsernameLabel => 'Username';

  @override
  String get authUsernameHint => 'lowercase letters, digits and _';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get signInNoAccount => 'No account? Sign up';

  @override
  String get signOut => 'Sign out';

  @override
  String get signUpCheckEmailTitle => 'Check your email';

  @override
  String signUpCheckEmailBody(String email) {
    return 'We sent a confirmation link to $email. You can sign in after tapping it.';
  }

  @override
  String get signUpBackToSignIn => 'Back to sign in';

  @override
  String get homeSignedIn =>
      'You\'re signed in. Camera and map are coming in the next sprints.';

  @override
  String get errorEmailInvalid => 'Enter a valid email address.';

  @override
  String get errorPasswordTooShort => 'Password must be at least 8 characters.';

  @override
  String get errorUsernameInvalid =>
      '3–20 characters: lowercase letters, digits or _.';

  @override
  String get errorUsernameTaken => 'This username is taken.';

  @override
  String get errorInvalidCredentials => 'Wrong email or password.';

  @override
  String get errorEmailNotConfirmed =>
      'Tap the confirmation link in your email first.';

  @override
  String get errorEmailInUse => 'An account with this email already exists.';

  @override
  String get errorWeakPassword => 'This password is too weak, try another one.';

  @override
  String get errorRateLimited => 'Too many attempts. Wait a bit and try again.';

  @override
  String get errorNetwork => 'Couldn\'t connect. Check your internet.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';
}
