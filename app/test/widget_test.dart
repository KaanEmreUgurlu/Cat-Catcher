import 'package:cat_catcher/app.dart';
import 'package:cat_catcher/core/theme/app_colors.dart';
import 'package:cat_catcher/data/repositories/auth_repository.dart';
import 'package:cat_catcher/ui/auth/widgets/sign_in_screen.dart';
import 'package:cat_catcher/ui/home/home_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_capture_services.dart';

void main() {
  // ÖĞREN: Widget testi, uygulamayı gerçek cihaz olmadan bellekte çizer.
  // Testte telefonun dili İngilizce (en-US) kabul edilir; metinler bu yüzden
  // İngilizce aranıyor.
  late FakeAuthRepository repo;

  setUp(() => repo = FakeAuthRepository());

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      CatCatcherApp(
        authRepository: repo,
        sightingRepository: FakeSightingRepository(),
        photoService: FakePhotoService(),
        locationService: FakeLocationService(),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('tema', () {
    Future<AppColors> pumpAndReadColors(
      WidgetTester tester,
      Brightness platformBrightness,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = platformBrightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await pumpApp(tester);
      return tester.element(find.byType(SignInScreen)).colors;
    }

    testWidgets('açık modda açık renkler kullanılır', (tester) async {
      final colors = await pumpAndReadColors(tester, Brightness.light);
      expect(colors.background, AppColors.light.background);
    });

    testWidgets('karanlık modda karanlık renkler kullanılır', (tester) async {
      final colors = await pumpAndReadColors(tester, Brightness.dark);
      expect(colors.background, AppColors.dark.background);
    });
  });

  group('giriş akışı', () {
    Finder field(String label) => find.descendant(
          of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
          matching: find.byType(CupertinoTextField),
        );

    Future<void> tapSignIn(WidgetTester tester) async {
      // Başlıkta da "Sign in" yazıyor; butonu türüyle ayırıyoruz.
      await tester.tap(find.widgetWithText(CupertinoButton, 'Sign in'));
      await tester.pumpAndSettle();
    }

    testWidgets('oturum yoksa giriş ekranı açılır', (tester) async {
      await pumpApp(tester);
      expect(find.byType(SignInScreen), findsOneWidget);
    });

    testWidgets('hatalı e-posta alan altında gösterilir', (tester) async {
      await pumpApp(tester);

      await tester.enterText(field('Email'), 'kaan');
      await tester.enterText(field('Password'), 'gizli-sifre');
      await tapSignIn(tester);

      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(repo.signInCalls, 0);
    });

    testWidgets('başarılı girişte ana ekrana geçilir', (tester) async {
      await pumpApp(tester);

      await tester.enterText(field('Email'), 'kaan@ornek.com');
      await tester.enterText(field('Password'), 'gizli-sifre');
      await tapSignIn(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('sunucu hatası ekranda gösterilir', (tester) async {
      repo.signInFailure = AuthFailure.invalidCredentials;
      await pumpApp(tester);

      await tester.enterText(field('Email'), 'kaan@ornek.com');
      await tester.enterText(field('Password'), 'yanlis-sifre');
      await tapSignIn(tester);

      expect(find.text('Wrong email or password.'), findsOneWidget);
      expect(find.byType(SignInScreen), findsOneWidget);
    });
  });
}
