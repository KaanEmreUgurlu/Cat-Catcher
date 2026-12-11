import 'package:flutter/widgets.dart';

/// Cat Catcher köşe yuvarlaklığı ölçüleri.
///
/// Tasarım dili "yüksek köşe yuvarlaklığı" istiyor; bu yüzden değerler
/// Material varsayılanlarından (4–12) belirgin biçimde büyük.
///
/// Kullanım:
/// ```dart
/// Container(decoration: BoxDecoration(borderRadius: AppRadius.card))
/// ```
abstract final class AppRadius {
  // ---------------------------------------------------------------------------
  // Ham değerler (double)
  // ---------------------------------------------------------------------------

  /// Küçük öğeler: rozet, etiket (chip).
  static const double sm = 8;

  /// Metin alanı, küçük buton.
  static const double md = 12;

  /// Ana buton, liste satırı kartı.
  static const double lg = 16;

  /// Kart, fotoğraf önizlemesi.
  static const double xl = 24;

  /// Alt panel (bottom sheet), yüzen panel.
  static const double xxl = 32;

  /// Tam yuvarlak uçlar (hap şekli). Yüksekliğin yarısından büyük her değer
  /// aynı sonucu verir.
  static const double pill = 999;

  // ---------------------------------------------------------------------------
  // Hazır BorderRadius nesneleri (en sık kullanılanlar)
  // ---------------------------------------------------------------------------

  static const BorderRadius button = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius card = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(pill));

  /// Alt panel: yalnızca üst köşeler yuvarlak.
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(xxl),
  );
}
