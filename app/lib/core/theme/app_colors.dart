import 'package:flutter/material.dart';

/// Cat Catcher renk rolleri.
///
/// Renkler "ne oldukları" ile değil, "ne işe yaradıkları" ile adlandırılır
/// (ör. `green` değil `brand`). Böylece karanlık modda aynı rol farklı bir
/// renge karşılık gelebilir.
///
/// Kullanım: `context.colors.brand`
// ÖĞREN: ThemeExtension, Flutter'ın ThemeData'sına kendi alanlarımızı eklememizi
// sağlar. copyWith ve lerp'i yazmak zorunlu; lerp açık↔karanlık geçiş
// animasyonunda kullanılır.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brand,
    required this.onBrand,
    required this.brandText,
    required this.brandSecondary,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.onDanger,
    required this.textPrimary,
    required this.textSecondary,
    required this.background,
    required this.border,
  });

  /// Ana marka rengi: butonlar, vurgular.
  final Color brand;

  /// [brand] zemin üzerindeki metin/ikon.
  final Color onBrand;

  /// Marka renginde yazılan metin ve ikonlar (zemin üzerinde).
  final Color brandText;

  /// İkincil yeşil.
  final Color brandSecondary;

  /// Kehribar: efsane, rozet, ödül.
  final Color accent;

  /// [accent] zemin üzerindeki metin.
  final Color onAccent;

  /// Kiremit: yaralı, acil durumlar.
  final Color danger;

  /// [danger] zemin üzerindeki metin/ikon.
  final Color onDanger;

  /// Ana metin.
  final Color textPrimary;

  /// İkincil metin.
  final Color textSecondary;

  /// Sayfa zemini.
  final Color background;

  /// Kenarlık ve pasif öğeler. Metin için KULLANMA (kontrast yetersiz).
  final Color border;

  // ---------------------------------------------------------------------------
  // Açık mod
  // ---------------------------------------------------------------------------
  static const light = AppColors(
    brand: Color(0xFF234F1E),
    onBrand: Color(0xFFF6F1E7), // Tabloda yok; zemin rengi seçildi (yüksek kontrast).
    brandText: Color(0xFF234F1E),
    brandSecondary: Color(0xFF466D1D),
    accent: Color(0xFFE9A23B),
    onAccent: Color(0xFF1C211B),
    danger: Color(0xFFC4513A),
    // ÖĞREN: Tabloda yok; kontrast hesabıyla seçildi. Kiremit üstünde krem
    // (#F6F1E7) ≈ 4,1:1 kalıyor (4,5 kuralını geçmiyor), beyaz ≈ 4,6:1.
    onDanger: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1C211B),
    textSecondary: Color(0xFF6B5E6E),
    background: Color(0xFFF6F1E7),
    border: Color(0xFFADADC9),
  );

  // ---------------------------------------------------------------------------
  // Karanlık mod
  // ---------------------------------------------------------------------------
  static const dark = AppColors(
    brand: Color(0xFF6FAE57),
    onBrand: Color(0xFF0E140D),
    brandText: Color(0xFF8CC46F),
    brandSecondary: Color(0xFF6FAE57), // Tabloda yok; şimdilik ana marka rengi.
    accent: Color(0xFFF0B04F),
    onAccent: Color(0xFF1C211B),
    danger: Color(0xFFE37A62),
    onDanger: Color(0xFF1C211B), // Tabloda yok; ≈ 5,7:1 kontrast.
    textPrimary: Color(0xFFEEF0EA),
    textSecondary: Color(0xFFABA1AD),
    background: Color(0xFF141A15),
    border: Color(0x14FFFFFF), // rgba(255,255,255,0.08) → 0.08 × 255 ≈ 0x14
  );

  // ---------------------------------------------------------------------------
  // ThemeExtension'ın zorunlu kıldığı iki metot
  // ---------------------------------------------------------------------------

  /// Bazı alanları değiştirilmiş bir kopya döndürür (C# `record` + `with`).
  @override
  AppColors copyWith({
    Color? brand,
    Color? onBrand,
    Color? brandText,
    Color? brandSecondary,
    Color? accent,
    Color? onAccent,
    Color? danger,
    Color? onDanger,
    Color? textPrimary,
    Color? textSecondary,
    Color? background,
    Color? border,
  }) {
    return AppColors(
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      brandText: brandText ?? this.brandText,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      background: background ?? this.background,
      border: border ?? this.border,
    );
  }

  /// Açık ↔ karanlık geçişinde renkleri yumuşakça karıştırır.
  /// `t` = 0 → bu tema, `t` = 1 → [other].
  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      brand: Color.lerp(brand, other.brand, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      brandText: Color.lerp(brandText, other.brandText, t)!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

/// Kısayol: `Theme.of(context).extension<AppColors>()!` yerine `context.colors`.
extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
