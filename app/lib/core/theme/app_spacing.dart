import 'package:flutter/widgets.dart';

/// Cat Catcher boşluk ölçüleri.
///
/// 4'ün katlarından oluşan bir ölçek kullanılır (4-pt grid). Boşlukları
/// hep bu ölçekten seçmek, ekranlar arasında tutarlı bir ritim sağlar.
///
/// Kullanım:
/// ```dart
/// const SizedBox(height: AppSpacing.md)
/// Padding(padding: AppSpacing.page, child: ...)
/// ```
abstract final class AppSpacing {
  // ---------------------------------------------------------------------------
  // Ölçek
  // ---------------------------------------------------------------------------

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  // ---------------------------------------------------------------------------
  // Hazır EdgeInsets nesneleri
  // ---------------------------------------------------------------------------

  /// Sayfa kenar boşluğu (sol-sağ). iOS'un kendi uygulamalarındaki
  /// 16–20 pt aralığına uyar.
  static const double pageHorizontal = 20;

  /// Sayfa içeriği için yatay kenar boşluğu.
  static const EdgeInsets page = EdgeInsets.symmetric(
    horizontal: pageHorizontal,
  );

  /// Kart içi boşluk.
  static const EdgeInsets card = EdgeInsets.all(lg);

  /// Liste satırı içi boşluk.
  static const EdgeInsets listTile = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );

  // ---------------------------------------------------------------------------
  // Dokunma hedefi
  // ---------------------------------------------------------------------------

  /// En küçük dokunma alanı (Apple HIG: 44 × 44 pt). Butonlar ve ikonlar
  /// bundan küçük olmamalı.
  static const double minTapTarget = 44;
}
