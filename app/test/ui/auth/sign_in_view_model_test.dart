import 'package:cat_catcher/data/repositories/auth_repository.dart';
import 'package:cat_catcher/ui/auth/view_models/auth_validators.dart';
import 'package:cat_catcher/ui/auth/view_models/sign_in_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repo;
  late SignInViewModel vm;

  // ÖĞREN: setUp her testten önce çalışır (xUnit'te constructor, NUnit'te
  // [SetUp]). Her test temiz bir repository ve ViewModel ile başlar.
  setUp(() {
    repo = FakeAuthRepository();
    vm = SignInViewModel(authRepository: repo);
  });

  test('geçersiz alanlar sunucuya gitmeden hata verir', () async {
    vm.emailChanged('kaan');
    vm.passwordChanged('123');

    final ok = await vm.submit();

    expect(ok, isFalse);
    expect(vm.emailError, FieldError.emailInvalid);
    expect(vm.passwordError, FieldError.passwordTooShort);
    expect(repo.signInCalls, 0);
  });

  test('doğru bilgilerle giriş yapılır', () async {
    vm.emailChanged('  kaan@ornek.com ');
    vm.passwordChanged('gizli-sifre');

    final ok = await vm.submit();

    expect(ok, isTrue);
    expect(repo.isSignedIn, isTrue);
    expect(vm.failure, isNull);
  });

  test('sunucu hatası failure olarak gösterilir', () async {
    repo.signInFailure = AuthFailure.invalidCredentials;
    vm.emailChanged('kaan@ornek.com');
    vm.passwordChanged('yanlis-sifre');

    final ok = await vm.submit();

    expect(ok, isFalse);
    expect(vm.failure, AuthFailure.invalidCredentials);
    expect(vm.isSubmitting, isFalse);
  });

  test('alan değişince eski hata temizlenir', () async {
    repo.signInFailure = AuthFailure.invalidCredentials;
    vm.emailChanged('kaan@ornek.com');
    vm.passwordChanged('yanlis-sifre');
    await vm.submit();

    vm.passwordChanged('yeni-deneme');

    expect(vm.failure, isNull);
  });

  test('gönderim sürerken isSubmitting true olur', () async {
    vm.emailChanged('kaan@ornek.com');
    vm.passwordChanged('gizli-sifre');
    final states = <bool>[];
    vm.addListener(() => states.add(vm.isSubmitting));

    await vm.submit();

    expect(states, [true, false]);
  });
}
