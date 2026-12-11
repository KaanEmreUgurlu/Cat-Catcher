import 'package:cat_catcher/data/repositories/auth_repository.dart';
import 'package:cat_catcher/ui/auth/view_models/auth_validators.dart';
import 'package:cat_catcher/ui/auth/view_models/sign_up_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repo;
  late SignUpViewModel vm;

  setUp(() {
    repo = FakeAuthRepository();
    vm = SignUpViewModel(authRepository: repo);
  });

  void fillValid({String username = 'tarcin_fan'}) {
    vm.usernameChanged(username);
    vm.emailChanged('kaan@ornek.com');
    vm.passwordChanged('gizli-sifre');
  }

  test('kullanıcı adı küçük harfe çevrilir', () async {
    fillValid(username: 'Tarcin_Fan');

    await vm.submit();

    expect(repo.lastSignUpUsername, 'tarcin_fan');
  });

  test('geçersiz kullanıcı adı reddedilir', () async {
    fillValid(username: 'ka');

    final result = await vm.submit();

    expect(result, isNull);
    expect(vm.usernameError, FieldError.usernameInvalid);
    expect(repo.signUpCalls, 0);
  });

  test('alınmış kullanıcı adı kayıttan önce yakalanır', () async {
    repo.takenUsernames = {'tarcin_fan'};
    fillValid();

    final result = await vm.submit();

    expect(result, isNull);
    expect(vm.usernameError, FieldError.usernameTaken);
    expect(repo.signUpCalls, 0);
  });

  test('e-posta doğrulaması gerekiyorsa adres saklanır', () async {
    fillValid();

    final result = await vm.submit();

    expect(result, SignUpResult.needsEmailConfirmation);
    expect(vm.confirmationSentTo, 'kaan@ornek.com');
  });

  test('sunucudaki kullanıcı adı yarışı alana yansır', () async {
    repo.signUpFailure = AuthFailure.usernameTaken;
    fillValid();

    await vm.submit();

    expect(vm.usernameError, FieldError.usernameTaken);
    expect(vm.failure, isNull);
  });

  test('diğer sunucu hataları failure olur', () async {
    repo.signUpFailure = AuthFailure.rateLimited;
    fillValid();

    await vm.submit();

    expect(vm.failure, AuthFailure.rateLimited);
  });
}
