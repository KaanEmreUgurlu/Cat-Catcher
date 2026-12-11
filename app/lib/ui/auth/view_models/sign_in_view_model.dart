import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth_repository.dart';
import 'auth_validators.dart';

/// Giriş ekranının durumu ve davranışı.
// ÖĞREN: ViewModel = ekranın beyni. ChangeNotifier, C#'taki
// INotifyPropertyChanged'in karşılığı: durum değişince notifyListeners()
// çağrılır, dinleyen ekran yeniden çizilir. ViewModel'de BuildContext ya da
// widget YOKTUR; bu yüzden düz bir birim testiyle test edilebilir.
class SignInViewModel extends ChangeNotifier {
  // ÖĞREN: `this._authRepository` (Dart 3.12): alanı doğrudan dolduran
  // isimli parametre. Alan özel (_ ile başlıyor) ama çağıran taraf
  // `SignInViewModel(authRepository: ...)` yazar; alt çizgi dışarıda görünmez.
  // C#'taki primary constructor'a benzer.
  SignInViewModel({required this._authRepository});

  final AuthRepository _authRepository;

  String _email = '';
  String _password = '';
  FieldError? _emailError;
  FieldError? _passwordError;
  AuthFailure? _failure;
  bool _isSubmitting = false;
  bool _disposed = false;

  FieldError? get emailError => _emailError;
  FieldError? get passwordError => _passwordError;
  AuthFailure? get failure => _failure;
  bool get isSubmitting => _isSubmitting;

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

  /// Başarılıysa `true`. Oturum açılınca ekranı AuthGate değiştirir.
  Future<bool> submit() async {
    if (_isSubmitting) return false;

    _emailError = AuthValidators.email(_email);
    _passwordError = AuthValidators.password(_password);
    if (_emailError != null || _passwordError != null) {
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _failure = null;
    notifyListeners();
    try {
      await _authRepository.signIn(email: _email, password: _password);
      return true;
    } on AuthFailureException catch (e) {
      _failure = e.failure;
      return false;
    } finally {
      _isSubmitting = false;
      _notifyIfAlive();
    }
  }

  // ÖĞREN: Tuzak! Giriş başarılı olunca AuthGate bu ekranı ağaçtan kaldırır
  // ve provider ViewModel'i dispose eder. `await` sonrasında
  // notifyListeners() çağırmak o zaman hata fırlatır ("used after being
  // disposed"). Bu yüzden async işlerden sonra önce hâlâ yaşıyor muyuz bakarız.
  void _notifyIfAlive() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
