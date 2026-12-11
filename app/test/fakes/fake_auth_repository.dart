import 'dart:async';

import 'package:cat_catcher/data/repositories/auth_repository.dart';

/// Testler için bellekte çalışan sahte AuthRepository.
// ÖĞREN: "Fake" = gerçek sınıfın basit, kontrol edilebilir kopyası
// (C#'ta elle yazılmış bir test double'ı). Testte istediğimiz hatayı ya da
// sonucu üretmesini söyleyebiliriz; internet ve gerçek hesap gerekmez.
class FakeAuthRepository implements AuthRepository {
  final _changes = StreamController<bool>.broadcast();
  bool _signedIn = false;

  /// Doluysa signIn bu hatayı fırlatır.
  AuthFailure? signInFailure;

  /// Doluysa signUp bu hatayı fırlatır.
  AuthFailure? signUpFailure;

  SignUpResult signUpResult = SignUpResult.needsEmailConfirmation;
  Set<String> takenUsernames = {};

  int signInCalls = 0;
  int signUpCalls = 0;
  String? lastSignUpUsername;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Stream<bool> get signedInChanges => _changes.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls++;
    if (signInFailure case final failure?) throw AuthFailureException(failure);
    _setSignedIn(true);
  }

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    signUpCalls++;
    lastSignUpUsername = username;
    if (signUpFailure case final failure?) throw AuthFailureException(failure);
    if (signUpResult == SignUpResult.signedIn) _setSignedIn(true);
    return signUpResult;
  }

  @override
  Future<bool> isUsernameAvailable(String username) async =>
      !takenUsernames.contains(username);

  @override
  Future<void> signOut() async => _setSignedIn(false);

  void _setSignedIn(bool value) {
    _signedIn = value;
    _changes.add(value);
  }
}
