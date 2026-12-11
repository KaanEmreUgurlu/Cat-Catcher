import 'package:cat_catcher/core/theme/app_colors.dart';
import 'package:cat_catcher/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ÖĞREN: Widget testi, uygulamayı gerçek cihaz olmadan bellekte çizer.
  // C#'taki bir birim testine benzer; `pumpWidget` = widget'ı ekrana koy.
  Future<AppColors> pumpAndReadColors(
    WidgetTester tester,
    Brightness platformBrightness,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = platformBrightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const CatCatcherApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(ThemePreviewPage));
    return context.colors;
  }

  testWidgets('Açık modda açık renkler kullanılır', (tester) async {
    final colors = await pumpAndReadColors(tester, Brightness.light);
    expect(colors.background, AppColors.light.background);
  });

  testWidgets('Karanlık modda karanlık renkler kullanılır', (tester) async {
    final colors = await pumpAndReadColors(tester, Brightness.dark);
    expect(colors.background, AppColors.dark.background);
  });
}
