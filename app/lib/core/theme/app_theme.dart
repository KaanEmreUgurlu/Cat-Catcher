import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Uygulamanın açık ve karanlık temaları.
///
/// Renkler yalnızca [AppColors]'tan gelir; burada yeni renk tanımlanmaz.
abstract final class AppTheme {
  static final ThemeData light = _build(AppColors.light, Brightness.light);
  static final ThemeData dark = _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    // ÖĞREN: ColorScheme, Material widget'larının (TextField, dialog vb.)
    // renk okuduğu yer. Kendi rollerimizi Material'ın rol adlarına eşliyoruz;
    // böylece ileride kullanılacak bir Material widget'ı da marka rengini alır.
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.brand,
      onPrimary: c.onBrand,
      secondary: c.accent,
      onSecondary: c.onAccent,
      error: c.danger,
      onError: c.onDanger,
      surface: c.background,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
      outlineVariant: c.border,
    );

    // ÖĞREN: Cupertino'nun varsayılan metin stilleri SF Pro, 17 pt ve iOS
    // harf aralığını içerir. Sıfırdan TextStyle yazsaydık bunlar kaybolurdu;
    // varsayılanı alıp copyWith ile yalnızca rengi değiştiriyoruz
    // (C#'taki `record with { ... }`).
    const cupertinoBase = CupertinoTextThemeData();

    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,

      // ÖĞREN: `context.colors` bu satır sayesinde çalışır; AppColors
      // nesnesini temaya takar.
      extensions: [c],

      // ÖĞREN: CupertinoTabBar, CupertinoNavigationBar gibi bileşenler
      // renklerini buradan alır. primaryColor için `brand` değil `brandText`
      // kullanılır: Cupertino bu rengi zemin üstündeki metin/ikonlarda
      // (aktif sekme, metin butonu) kullanıyor.
      cupertinoOverrideTheme: NoDefaultCupertinoThemeData(
        brightness: brightness,
        primaryColor: c.brandText,
        primaryContrastingColor: c.onBrand,
        scaffoldBackgroundColor: c.background,
        // Yarı saydam: ileride BackdropFilter ile buzlu cam efekti verilecek.
        barBackgroundColor: c.background.withValues(alpha: 0.85),
        textTheme: CupertinoTextThemeData(
          primaryColor: c.brandText,
          textStyle: cupertinoBase.textStyle.copyWith(color: c.textPrimary),
          navTitleTextStyle:
              cupertinoBase.navTitleTextStyle.copyWith(color: c.textPrimary),
          navLargeTitleTextStyle: cupertinoBase.navLargeTitleTextStyle
              .copyWith(color: c.textPrimary),
        ),
      ),
    );
  }
}
