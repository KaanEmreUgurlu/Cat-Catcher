import 'package:flutter/animation.dart';

/// Hareket dili: animasyon süreleri ve eğrileri.
///
/// Gerekçe ve örnekler: docs/HAREKET_DILI.md. Renklerde olduğu gibi süre ve
/// eğri değerlerini koda gömme; buradan oku.
// ÖĞREN: Animasyon "hissi" büyük ölçüde iki şeyden gelir: SÜRE ve EĞRİ
// (curve). Eğri, hareketin zamana göre nasıl hızlanıp yavaşladığıdır.
// easeOut = hızlı başlar, yavaşlayarak durur; ekrana giren öğeye "yerine
// oturuyor" hissi verir. Tüm ekranlar aynı değerleri kullanınca uygulama
// tek bir elden çıkmış gibi görünür.
abstract final class AppMotion {
  /// Basınca küçülme.
  static const Duration press = Duration(milliseconds: 120);

  /// Küçük durum değişimleri, crossfade.
  static const Duration fast = Duration(milliseconds: 200);

  /// Kart girişi, panel açılışı.
  static const Duration medium = Duration(milliseconds: 320);

  /// Büyük açılış (ör. yeni kedi keşfi).
  static const Duration slow = Duration(milliseconds: 600);

  /// Bilgi taşıyan hareket: puan dolması, grafik çizilmesi.
  static const Duration reveal = Duration(milliseconds: 1200);

  /// Kademeli girişte iki öğe arasındaki gecikme.
  static const Duration stagger = Duration(milliseconds: 60);

  /// Ekrana giren öğeler.
  static const Curve enter = Curves.easeOutCubic;

  /// Ekrandan çıkan öğeler.
  static const Curve exit = Curves.easeInCubic;

  /// Basılı buton/kart ölçeği.
  static const double pressedScale = 0.96;
}
