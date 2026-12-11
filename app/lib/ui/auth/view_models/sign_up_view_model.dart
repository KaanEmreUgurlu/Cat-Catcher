import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth_repository.dart';
import 'auth_validators.dart';

/// Kayıt ekranının durumu ve davranışı.
class SignUpViewModel extends ChangeNotifier {
  SignUpViewModel({required this._authRepository});

  final AuthRepository _authRepository;

  String _username = '';
  String _email = '';
  String _password = '';
  FieldError? _usernameError;
  FieldError? _emailError;
  FieldError? _passwordError;
  AuthFailure? _failure;
  bool _isSubmitting = false;
  String? _confirmationSentTo;
  bool _disposed = false;

  FieldError? get usernameError => _usernameError;
  FieldError? get emailError => _emailError;
  FieldError? get passwordError => _passwordError;
  AuthFailure? get failure => _failure;
  bool get isSubmitting => _isSubmitting;

  /// Doluysa doğrulama e-postası bu adrese gönderildi; ekran bilgi gösterir.
  String? get confirmationSentTo => _confirmationSentTo;

  void usernameChanged(String value) {
    // Kullanıcı adı veri tabanında küçük harfle saklanır.
    _username = value.trim().toLowerCase();
    _usernameError = null;
    _failure = null;
    notifyListeners();
  }

  void emailChanged(String value) {
    _email = value.trim();
    _emailError = null;
    _failure = null;
    notifyListeners();
  }

  void passwordChanged(String value) {
    _password = value;
    _passwordError = null;
    _failure = null;
    notifyListeners();
  }

  Future<SignUpResult?> submit() async {
    if (_isSubmitting) return null;

    _usernameError = AuthValidators.username(_username);
    _emailError = AuthValidators.email(_email);
    _passwordError = AuthValidators.password(_password);
    if (_usernameError != null || _emailError != null || _passwordError != null) {
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _failure = null;
    notifyListeners();
    try {
      if (!await _authRepository.isUsernameAvailable(_username)) {
        _usernameError = FieldError.usernameTaken;
        return null;
      }
      final result = await _authRepository.signUp(
        email: _email,
        password: _password,
        username: _username,
      );
      if (result == SignUpResult.needsEmailConfirmation) {
        _confirmationSentTo = _email;
      }
      return result;
    } on AuthFailureException catch (e) {
      // Kullanıcı adı yarışı (kontrolden sonra başkası aldı) alana yansısın.
      if (e.failure == AuthFailure.usernameTaken) {
        _usernameError = FieldError.usernameTaken;
      } else {
        _failure = e.failure;
      }
      return null;
    } finally {
      _isSubmitting = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
