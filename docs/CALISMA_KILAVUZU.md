# Cat Catcher — Çalışma Kılavuzu

**Konu:** Sprint 1 · Adım 1 — Tasarım sistemi ve tema
**Hazırlanma:** 11 Aralık 2026
**Kimin için:** Kaan (C# ve SQL biliyor, Flutter/Dart'a yeni)

Bu kılavuz bilgisayardan uzakta da okunabilsin diye kod parçalarını içinde taşır. `OGRENME_NOTLARI.md` kısa bir özetti; burada aynı konuları adım adım, C# karşılıklarıyla ve alıştırmalarla açıyoruz.

**Nasıl çalışılır?**

1. Bölüm 1'i (Dart'ı C# gözüyle) bir kez baştan sona oku.
2. Bölüm 2–7'de her dosyayı, kodu yanında açıkken oku.
3. Bölüm 8'deki alıştırmaları bilgisayarda yap.
4. Bölüm 9'daki soruları cevaplarına bakmadan kâğıda yaz, sonra Ek A ile karşılaştır.
5. Takıldığın yerleri not al, oturumda sor.

---

## İçindekiler

1. Dart'ı C# gözüyle okumak
2. Büyük resim: tema nasıl akıyor?
3. `app_colors.dart` — renk rolleri
4. `app_theme.dart` — açık ve karanlık tema
5. `app_spacing.dart` ve `app_radius.dart` — ölçüler
6. `main.dart` — uygulamanın girişi
7. `widget_test.dart` — ilk testimiz
8. Uygulamalı alıştırmalar
9. Kendini sına (sorular)
10. Sıradaki adımlara hazırlık
- Ek A: Cevaplar
- Ek B: Kavram sözlüğü

---

## 1. Dart'ı C# gözüyle okumak

Dart, C#'a çok benzeyen bir dil. Aşağıdaki tablo bu adımda karşılaştığın her söz dizimini kapsıyor.

| Dart | C# karşılığı | Örnek (bizim koddan) |
|---|---|---|
| `final x = ...;` | `readonly` / bir kez atanan yerel değişken | `final c = context.colors;` |
| `const X(...)` | Derleme zamanı sabiti (C#'ta nesne için tam karşılığı yok) | `const SizedBox(height: 12)` |
| `static const` | `const` alan | `static const double md = 12;` |
| `static final` | `static readonly` | `static final ThemeData light = ...` |
| `Color?` | `Color?` (nullable) | `Color? brand` |
| `a ?? b` | `a ?? b` | `brand ?? this.brand` |
| `x!` | `x!` (null değil diye söz verme) ama Dart'ta **çalışırken kontrol edilir**, null ise hata fırlatır | `child!` |
| `({required this.brand})` | `required` özellik + named argüman | `AppColors({required this.brand, ...})` |
| `extension X on BuildContext` | Extension method (`static class` + `this`) | `context.colors` |
| `abstract final class` | `static class` (örneği alınamaz, türetilemez) | `AppSpacing`, `AppRadius`, `AppTheme` |
| `(String, Color, Color)` | `(string, Color, Color)` tuple | `swatches` listesi |
| `final (a, b, c) = t;` | `var (a, b, c) = t;` (deconstruction) | `final (name, bg, fg) = swatches[i];` |
| `(_, _) => ...` | `(_, _) => ...` (discard) | `separatorBuilder` |
| `<T>[...]` | `new List<T> { ... }` | `<(String, Color, Color)>[...]` |
| `async` / `await` / `Future<T>` | `async` / `await` / `Task<T>` | test dosyası |
| `@override` | `override` anahtar sözcüğü | `build`, `copyWith`, `lerp` |
| `super.key` | `: base(key)` | `const CatCatcherApp({super.key});` |
| `///` yorum | `/// <summary>` XML yorumu | sınıf açıklamaları |

### `const` ile `final` farkı (sık sorulur)

- `final`: değer **çalışırken** bir kez hesaplanır, sonra değişmez.
- `const`: değer **derlerken** bilinir. Flutter aynı `const` widget'ı tekrar tekrar yaratmaz, bir kez oluşturup paylaşır. Bu performans kazancıdır; o yüzden Flutter kodunda her yerde `const` görürsün.
- `AppTheme.light` neden `const` değil de `static final`? Çünkü `ThemeData(...)` yapıcısı `const` değil, içinde hesaplama var. Bir ifade `const` olamıyorsa `final` kullanılır.

### Widget nedir? (tek paragraf)

Flutter'da ekrandaki her şey bir **widget**: metin, boşluk, renkli kutu, hatta tüm uygulama. Widget'lar iç içe geçerek bir **ağaç** oluşturur. `StatelessWidget` kendi durumu olmayan, yalnızca aldığı bilgiye göre çizilen widget'tır; tek işi `build` metodunda "beni neyle çiz" sorusunu cevaplamaktır. C#'taki bir WPF/XAML ağacına ya da Razor bileşenine benzetebilirsin.

---

## 2. Büyük resim: tema nasıl akıyor?

Bu adımda yazılan dört dosyanın birbirine nasıl bağlandığı:

```
app_colors.dart          app_spacing.dart     app_radius.dart
  AppColors.light          AppSpacing.md        AppRadius.card
  AppColors.dark           AppSpacing.page      ...
        │                        │                  │
        ▼                        │                  │
app_theme.dart                   │                  │
  AppTheme.light  ── ThemeData   │                  │
  AppTheme.dark   ── ThemeData   │                  │
        │                        │                  │
        ▼                        ▼                  ▼
main.dart:  MaterialApp(theme, darkTheme, themeMode) → ThemePreviewPage
```

Çalışırken widget ağacı kabaca şöyle görünür:

```
CatCatcherApp
└─ MaterialApp            ← telefonun ayarına göre light/dark ThemeData seçer
   └─ Theme (AnimatedTheme)   ← seçilen ThemeData ağaca buradan "yayınlanır"
      └─ DefaultTextStyle    ← builder: ile eklediğimiz katman
         └─ Navigator
            └─ ThemePreviewPage
               └─ CupertinoPageScaffold
                  └─ CustomScrollView
                     ├─ CupertinoSliverNavigationBar ("Tema")
                     └─ SliverPadding → SliverList (3 renk kutusu)
```

**Ana fikir:** Renk bir yerde tanımlanır (`AppColors`), temaya bir kez takılır (`extensions: [c]`), her widget ağaçta yukarı çıkarak onu bulur (`context.colors`). Hiçbir ekran renk değeri yazmaz. Karanlık mod bu sayede "bedava" gelir: ekran `c.background` der; hangi rengin geleceğine tema karar verir.

C# karşılığı: `AppColors` bir yapılandırma nesnesi, `MaterialApp` onu DI konteynerine kaydeden yer, `context.colors` de `IServiceProvider.GetService<AppColors>()` çağrısı gibi.

---

## 3. `app_colors.dart` — renk rolleri

### 3.1 Renkler "ne işe yaradıkları" ile adlandırılır

```dart
final Color brand;      // "yeşil" değil, "marka"
final Color onBrand;    // marka zemininin ÜSTÜNDEKİ metin
final Color danger;     // "kırmızı" değil, "tehlike"
```

Neden? Açık modda `brand` = `#234F1E` (koyu yeşil), karanlık modda `#6FAE57` (açık yeşil). Alanın adı `darkGreen` olsaydı karanlık modda yalan söylerdi. Rol adı her iki modda da doğru kalır.

**`onX` kuralı:** `onBrand`, "brand zemininin üstüne yazılacak renk" demek. Buton yeşilse üstündeki yazı `onBrand`'dir. Bu çiftler hep birlikte seçilir ki kontrast tutsun.

### 3.2 `ThemeExtension` nedir?

Flutter'ın `ThemeData`'sı Material'ın kendi alanlarını taşır (`primary`, `error`...). `accent`, `brandText` gibi bize özgü roller orada yok. `ThemeExtension<AppColors>` bize "ThemeData'ya kendi sınıfını ekle" imkânı verir.

Karşılığında iki metot yazmak zorundayız:

| Metot | Ne yapar | C# karşılığı |
|---|---|---|
| `copyWith({...})` | Bazı alanları değişmiş bir kopya döndürür | `record with { Brand = ... }` |
| `lerp(other, t)` | İki tema arasında ara değer üretir (`t` 0 → bu, 1 → diğeri) | Animasyonda ara kare hesabı |

`copyWith` içindeki desen:

```dart
brand: brand ?? this.brand,
```

"Yeni değer verildiyse onu, verilmediyse eskisini kullan." Parametre `Color?` (nullable) olduğu için "verilmedi" = `null`.

`lerp` içindeki desen:

```dart
brand: Color.lerp(brand, other.brand, t)!,
```

`Color.lerp` dönüşü `Color?` olduğundan sona `!` konmuş. İki renk de null olmadığı için sonuç asla null değildir; `!` derleyiciye "bana güven" demektir.

**`lerp`'i biz hiç çağırmıyoruz.** Telefon açıktan karanlığa geçince `MaterialApp` iki `ThemeData` arasında kısa bir animasyon yapar. Animasyonun her karesinde `ThemeData.lerp` çağrılır, o da bizim `AppColors.lerp`'imizi çağırır. Bu bir "framework bizi çağırır" örneği (C#'ta bir arayüzü uygulayıp kütüphaneye vermek gibi).

### 3.3 Hex renk okuma

```dart
Color(0xFF234F1E)
//      AARRGGBB
//      FF = tam opak, 23 = kırmızı, 4F = yeşil, 1E = mavi
```

Karanlık moddaki kenarlık:

```dart
border: Color(0x14FFFFFF), // rgba(255,255,255,0.08)
```

`0x14` = 20. 20 / 255 ≈ 0,078 ≈ %8 opaklık. Yani "%8 görünür beyaz".

### 3.4 Kontrast hesabı ve `onDanger`

Okunabilirlik kuralı: metin ile zemini arasında en az **4,5:1** kontrast (WCAG AA).

Formül (bilmek yeter, ezberlemek gerekmez):

```
oran = (L_açık + 0,05) / (L_koyu + 0,05)
L = rengin "göreli parlaklığı" (0 = siyah, 1 = beyaz)
```

Kiremit (`#C4513A`) üstünde:

| Metin rengi | Oran | Sonuç |
|---|---|---|
| Krem `#F6F1E7` | ≈ 4,1:1 | ✗ geçmiyor |
| Beyaz `#FFFFFF` | ≈ 4,6:1 | ✓ geçiyor |

Bu yüzden açık modda `onDanger` beyaz. Tasarım tablosunda bu rol yoktu; sayıyla karar verildi. Tezde "renk seçimleri erişilebilirlik ölçütüne göre doğrulandı" diye yazabileceğin türden bir karar.

### 3.5 `context.colors` kısayolu

```dart
extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
```

- `extension ... on BuildContext`: C#'taki extension method. `BuildContext` sınıfına dokunmadan ona `colors` diye bir özellik ekliyoruz.
- `Theme.of(this)`: ağaçta yukarı çıkıp en yakın `Theme`'i bulur.
- `.extension<AppColors>()`: o temaya takılmış `AppColors`'ı getirir; yoksa `null`.
- `!`: "null olamaz" sözü. Takılmamışsa **çalışırken** hata verir (derleyici yakalayamaz).

---

## 4. `app_theme.dart` — açık ve karanlık tema

### 4.1 Tek fabrika, iki tema

```dart
static final ThemeData light = _build(AppColors.light, Brightness.light);
static final ThemeData dark  = _build(AppColors.dark,  Brightness.dark);
```

İki tema aynı `_build` metodundan çıkar; tek fark verilen renk seti. Bir ayarı değiştirmek istersen bir yerde değiştirirsin, iki mod da etkilenir (DRY). `_` ile başlayan isim Dart'ta **dosyaya özel** (`private`) demektir.

### 4.2 `ColorScheme` eşlemesi

| Bizim rolümüz | Material rolü | Kim kullanır? |
|---|---|---|
| `brand` / `onBrand` | `primary` / `onPrimary` | Material butonları, seçili öğeler |
| `accent` / `onAccent` | `secondary` / `onSecondary` | FAB, chip vb. |
| `danger` / `onDanger` | `error` / `onError` | Form hata metni |
| `background` / `textPrimary` | `surface` / `onSurface` | Kart, sayfa, dialog |
| `textSecondary` | `onSurfaceVariant` | İkincil yazılar |
| `border` | `outline`, `outlineVariant` | Çerçeveler, ayırıcılar |

Neden? Cupertino ağırlıklı çalışsak da arada bir Material widget'ı (ör. bir `TextField`, bir `SnackBar`) kullanırsak marka renklerimizi otomatik alsın, mor varsayılan Material rengi çıkmasın.

### 4.3 Cupertino teması: `cupertinoOverrideTheme`

`CupertinoNavigationBar`, `CupertinoTabBar`, `CupertinoButton` gibi iOS bileşenleri renklerini `ThemeData`'dan değil, `CupertinoThemeData`'dan okur. `cupertinoOverrideTheme` iki dünyayı birbirine bağlar.

İki önemli karar:

**a) `primaryColor: c.brandText` (brand değil).** Cupertino bu rengi zemin üstündeki metin ve ikonlarda kullanır (aktif sekme ikonu, "Kaydet" metin butonu). Karanlık modda `brand` (`#6FAE57`) koyu zemin üstünde biraz sönük kalır; `brandText` (`#8CC46F`) metin için seçilmiş daha açık tondur.

**b) Varsayılan stili alıp yalnızca rengi değiştirmek:**

```dart
const cupertinoBase = CupertinoTextThemeData();
textStyle: cupertinoBase.textStyle.copyWith(color: c.textPrimary),
```

`cupertinoBase.textStyle` içinde iOS'un yazı boyutu (17 pt), harf aralığı ve font bilgisi hazır gelir. `TextStyle(color: ...)` diye sıfırdan yazsaydık bunların hepsi kaybolurdu ve metin "iOS gibi" durmazdı. `copyWith` = "her şeyi koru, yalnızca rengi değiştir".

**c) Yarı saydam bar:** `barBackgroundColor: c.background.withValues(alpha: 0.85)`. Sprint 4'te `BackdropFilter` ile buzlu cam efekti eklenince arkadaki içerik bulanık görünecek.

### 4.4 Kilit satır: `extensions: [c]`

```dart
extensions: [c],
```

`AppColors` nesnesini `ThemeData`'ya takan satır bu. Silinirse kod yine **derlenir**, ama ilk `context.colors` çağrısında uygulama "Null check operator used on a null value" hatasıyla çöker. Bölüm 8'deki 3. alıştırmada bunu bilerek deneyeceksin.

---

## 5. `app_spacing.dart` ve `app_radius.dart` — ölçüler

### 5.1 4-pt ızgara

```dart
xxs 2 · xs 4 · sm 8 · md 12 · lg 16 · xl 24 · xxl 32 · xxxl 48
```

Tüm boşluklar 4'ün katı (2 hariç, ince ayar için). Ekranlar arasında görsel ritim tutarlı olur. Kodda `SizedBox(height: 13)` gibi rastgele bir sayı görürsen bu kuralı bozuyor demektir.

### 5.2 Hazır nesneler

```dart
static const EdgeInsets page = EdgeInsets.symmetric(horizontal: 20);
static const BorderRadius card = BorderRadius.all(Radius.circular(24));
static const BorderRadius sheet = BorderRadius.vertical(top: Radius.circular(32));
```

Ham sayı (`double`) bir yerde, sık kullanılan kalıplar (`EdgeInsets`, `BorderRadius`) bir yerde. Her ekran `AppRadius.card` der; kart köşesini 24'ten 20'ye çekmek tek satırlık iş olur.

### 5.3 `abstract final class`

Bu sınıflardan nesne yaratılmaz (`AppSpacing()` yazılamaz), türetilemez. Yalnızca sabit taşıyan bir "isim alanı" gibi davranır. C#'taki `static class`'ın Dart 3 karşılığı.

### 5.4 Küçük ama önemli iki değer

- `pill = 999`: Yüksekliğin yarısından büyük her yarıçap kenarları tam yuvarlak yapar (hap şekli). 999, "her zaman yeterince büyük" demek.
- `minTapTarget = 44`: Apple'ın en küçük dokunma alanı önerisi (44 × 44 pt). Küçük ikon butonları bunun altına düşmemeli.

---

## 6. `main.dart` — uygulamanın girişi

### 6.1 Neden `CupertinoApp` değil de `MaterialApp`?

iOS görünümü istiyoruz; ilk akla gelen `CupertinoApp`. Ama:

- Kendi renklerimiz (`AppColors`) bir `ThemeExtension` ve yalnızca `ThemeData`'ya takılabiliyor.
- `ThemeData`'yı ağaca koyan `MaterialApp`; `CupertinoApp` koymaz.
- `MaterialApp` içinde Cupertino widget'larını kullanmak tamamen serbest.

Yani "uygulama kabı Material, içerik Cupertino". Kullanıcı farkı görmez.

### 6.2 Karanlık mod üç satırda

```dart
theme: AppTheme.light,
darkTheme: AppTheme.dark,
themeMode: ThemeMode.system,
```

`ThemeMode.system`: telefonun ayarına uy. İleride ayarlar ekranına "Açık / Koyu / Sistem" seçeneği koyarsak değiştireceğimiz tek değer bu.

### 6.3 Tuzak: sarı çift alt çizgi

`MaterialApp`, üstünde Material zemini (ör. `Scaffold`) olmayan `Text`'leri bilerek **kırmızı yazı + sarı çift alt çizgi** ile gösterir. "Burada bir şey eksik" demenin yolu bu. Biz `Scaffold` yerine `CupertinoPageScaffold` kullandığımız için bu uyarıya düşüyorduk.

Çözüm:

```dart
builder: (context, child) => DefaultTextStyle(
  style: CupertinoTheme.of(context).textTheme.textStyle,
  child: child!,
),
```

- `builder`, `MaterialApp`'in tüm sayfaların etrafına bir katman eklememize izin verir. `child` aslında sayfaları taşıyan `Navigator`'dür.
- `DefaultTextStyle`: altındaki stilsiz tüm `Text`'lere varsayılan stil verir. Biz Cupertino'nun metin stilini veriyoruz.
- `child!`: `child` tipi `Widget?`; burada her zaman dolu olduğunu bildiğimiz için `!`.

### 6.4 `ThemePreviewPage` (geçici)

Bu sayfa yalnızca temanın çalıştığını görmek için var; giriş ekranı gelince silinecek. Yine de iki yeni kavram içeriyor:

**Sliver:** `CustomScrollView` kaydırılabilir bir alan; içine "sliver" denen parçalar dizilir. `CupertinoSliverNavigationBar`, iOS Ayarlar uygulamasındaki büyük başlık: aşağı kaydırınca küçülüp üst çubuğa yerleşir. Bu efekt yalnızca sliver olarak mümkündür çünkü başlığın kaydırma miktarını bilmesi gerekir.

**Record ve deconstruction:**

```dart
final swatches = <(String, Color, Color)>[
  ('brand', c.brand, c.onBrand),
  ...
];
final (name, bg, fg) = swatches[i];
```

C#'taki `List<(string, Color, Color)>` ve `var (name, bg, fg) = ...` ile birebir aynı.

---

## 7. `widget_test.dart` — ilk testimiz

```dart
tester.platformDispatcher.platformBrightnessTestValue = platformBrightness;
addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

await tester.pumpWidget(const CatCatcherApp());
await tester.pumpAndSettle();

final context = tester.element(find.byType(ThemePreviewPage));
return context.colors;
```

Satır satır:

| Satır | Ne yapar | C# / xUnit karşılığı |
|---|---|---|
| `platformBrightnessTestValue = ...` | "Telefon karanlık modda" diye taklit eder | Bir bağımlılığı mock'lamak |
| `addTearDown(...)` | Test bitince taklidi geri alır | `Dispose` / `[TearDown]` |
| `pumpWidget(...)` | Uygulamayı bellekte çizer | Sistemi test altında kurmak (Arrange) |
| `pumpAndSettle()` | Animasyon bitene kadar kare çizmeye devam eder | Asenkron işin bitmesini beklemek |
| `find.byType(...)` | Ağaçta bir widget'ı bulur | LINQ `.OfType<T>().Single()` |
| `tester.element(...)` | O widget'ın `BuildContext`'ini verir | — |
| `expect(a, b)` | Doğrulama | `Assert.Equal(b, a)` |

Test ne kanıtlıyor? "Telefon açık moddaysa ekran açık renkleri, karanlıktaysa karanlık renkleri alıyor." Yani tema zinciri (Bölüm 2'deki şema) uçtan uca çalışıyor.

Çalıştırmak için: `cd app` → `flutter test`.

---

## 8. Uygulamalı alıştırmalar

Her alıştırmadan sonra değişikliği geri al (`git checkout -- <dosya>` ya da Ctrl+Z).

**Alıştırma 1 — Çalıştır ve izle**
`cd app` → `flutter run`. Uygulama açıkken telefonu/emülatörü karanlık moda al. Renklerin bir anda değil, kısa bir geçişle değiştiğine dikkat et. Bu geçiş `lerp`'in işi.

**Alıştırma 2 — Sarı çizgiyi gör**
`main.dart`'taki `builder:` bloğunu yoruma al, hot restart (R) yap. Ne görüyorsun? Geri al.

**Alıştırma 3 — Kilit satırı sök**
`app_theme.dart`'ta `extensions: [c],` satırını yoruma al.
- `flutter analyze` çalıştır: hata var mı?
- Uygulamayı çalıştır: ne oluyor, hata mesajı tam olarak ne?
- `flutter test` çalıştır: hangi testler kırılıyor?
Geri al. Çıkarılacak ders: bazı hatalar ancak çalışırken ortaya çıkar; testler bu yüzden var.

**Alıştırma 4 — Yeni bir renk kutusu ekle**
`ThemePreviewPage`'deki `swatches` listesine `('secondary', c.brandSecondary, c.onBrand)` ekle. Hot reload (r) yap. Hiçbir yerde renk kodu yazmadan yeni kutunun iki modda da doğru göründüğünü kontrol et.

**Alıştırma 5 — Köşe yuvarlaklığı**
`AppRadius.xl` değerini 24'ten 8'e çek, hot reload yap. Tek satırla tüm kartların değiştiğini gör. Geri al.

**Alıştırma 6 — Kendi testini yaz**
`widget_test.dart`'a yeni bir test ekle: karanlık modda `colors.brand`'in `AppColors.dark.brand` olduğunu doğrulasın. `flutter test` ile çalıştır.

**Alıştırma 7 (zor) — Kontrastı kendin hesapla**
Bir çevrimiçi kontrast hesaplayıcıda (ör. WebAIM Contrast Checker) şu çiftleri dene ve tabloyu doldur:

| Zemin | Metin | Oran | 4,5'u geçer mi? |
|---|---|---|---|
| `#234F1E` | `#F6F1E7` | | |
| `#6FAE57` | `#0E140D` | | |
| `#F6F1E7` | `#ADADC9` | | |
| `#141A15` | `#ABA1AD` | | |

Üçüncü satırın sonucu, CLAUDE.md'deki "`#ADADC9` metin için kullanılmaz" kuralını açıklıyor mu?

---

## 9. Kendini sına

Cevapları kâğıda yaz, sonra Ek A'ya bak.

**Kavram**

1. `final` ile `const` arasındaki fark nedir? `AppTheme.light` neden `const` olamadı?
2. Renklere neden `green`, `red` değil de `brand`, `danger` gibi adlar verildi?
3. `onBrand` ne anlama gelir?
4. `ThemeExtension` hangi sorunu çözüyor?
5. `lerp` metodunu kim, ne zaman çağırıyor?
6. `ColorScheme` eşlemesini neden yaptık, hiç Material widget'ı kullanmasak bile?

**"Bu satır ne yapar / silersek ne olur?"**

7. `extensions: [c],` silinirse hata derlemede mi çalışırken mi çıkar? Hata mesajı ne olur?
8. `builder:` bloğu silinirse ekranda ne görürüz, neden?
9. `MaterialApp` yerine `CupertinoApp` yazsaydık `context.colors` neden çalışmazdı?
10. `cupertinoBase.textStyle.copyWith(color: ...)` yerine `TextStyle(color: ...)` yazsaydık ne kaybederdik?
11. Testte `pumpAndSettle()` yerine yalnızca `pump()` olsaydı ne riski olurdu?
12. `addTearDown(...)` satırı silinirse ne olabilir?

**Hata bul**

13. Bu kodda iki kural ihlali var. Hangileri?

```dart
Container(
  padding: const EdgeInsets.all(15),
  color: const Color(0xFF234F1E),
  child: Text('Kedi', style: TextStyle(color: Color(0xFFADADC9))),
)
```

14. Bu satırın sorunu ne?

```dart
final colors = Theme.of(context).extension<AppColors>();
Container(color: colors.background);
```

**Tasarım kararı**

15. Cupertino'nun `primaryColor`'ı için neden `brandText` seçildi?
16. Açık modda `onDanger` neden krem değil beyaz?

---

## 10. Sıradaki adımlara hazırlık

Sprint 1'in kalanı: **Supabase projesi, giriş/kayıt, veri tabanı şeması.** SQL arka planın burada çok işe yarayacak. Okumadan önce bilmen iyi olacak kavramlar:

| Kavram | Bir cümlede | Senin bildiğin karşılığı |
|---|---|---|
| **Supabase** | Hazır Postgres + kimlik doğrulama + dosya depolama sunan servis | Barındırılan bir SQL Server + ASP.NET Identity |
| **Migration** | Şema değişikliğini sırayla uygulanan SQL dosyası olarak saklamak | EF Core migration'ları |
| **RLS (Row Level Security)** | Postgres'in "bu kullanıcı hangi satırları görebilir" kuralı; sorguya otomatik `WHERE` eklenir gibi çalışır | SQL Server'daki Row-Level Security / security policy |
| **`auth.uid()`** | RLS kuralı içinde "şu an giriş yapmış kullanıcının id'si" | `User.Identity` |
| **View (görünüm)** | Tabloya filtrelenmiş/dönüştürülmüş bir pencere | SQL Server view |
| **PostGIS** | Postgres'e coğrafi veri tipi ve fonksiyonları ekleyen eklenti | SQL Server `geography` tipi |

**Gizlilik bağlantısı:** CLAUDE.md'deki 1 numaralı kural ("tam konum asla istemciye gönderilmez") tam olarak RLS + view ile uygulanacak: tam koordinat tabloda kalacak, uygulama yalnızca kaba bölgeyi veren bir view'dan okuyacak. Şema adımında bunu ayrıntılı göreceğiz.

**Ön okuma önerisi:** `docs/DEVIR_NOTU.md` bölüm 8 (Teknik mimari ve ana tablolar).

---

## Ek A: Cevaplar

**1.** `final` çalışırken bir kez atanır; `const` derlerken bilinir ve paylaşılır. `ThemeData(...)` yapıcısı `const` değil (içinde hesaplama var), bu yüzden `static final` kullanıldı.

**2.** Karanlık modda aynı rol farklı bir renge karşılık geliyor. `darkGreen` adlı bir alan karanlık modda açık yeşil tutsaydı adı yanıltıcı olurdu. Rol adı her iki modda da doğru.

**3.** "brand zemininin üstüne yazılan metin/ikon rengi". Örneğin yeşil butonun üstündeki yazı.

**4.** `ThemeData` yalnızca Material'ın rollerini taşır. `ThemeExtension`, kendi renk rollerimizi temanın parçası yapıp `Theme.of(context)` üzerinden okumamızı ve mod geçişinde animasyonlu değişmesini sağlar.

**5.** Biz çağırmıyoruz. Tema değişince `MaterialApp` içindeki `AnimatedTheme` animasyon karelerinde `ThemeData.lerp`'i, o da `AppColors.lerp`'i çağırır.

**6.** İleride kullanılacak herhangi bir Material widget'ı (TextField, SnackBar, dialog) Material'ın varsayılan morunu değil, marka renklerimizi alsın diye. Önleyici bir karar.

**7.** Çalışırken. Kod derlenir; `context.colors` içindeki `!` null'a çarpınca "Null check operator used on a null value" hatası alınır. Widget testleri de kırılır.

**8.** Kırmızı yazılı, sarı çift alt çizgili metinler. `MaterialApp`, Material zemini olmayan `Text`'leri bu şekilde uyarı olarak gösterir; `CupertinoPageScaffold` bir Material zemini değil.

**9.** `CupertinoApp` ağaca `ThemeData` koymaz. `Theme.of(context)` varsayılan bir `ThemeData` döndürür; içinde `AppColors` olmadığından `extension<AppColors>()` null döner ve `!` hata fırlatır.

**10.** iOS'un varsayılan font ayarları, 17 pt boyut ve harf aralığı. Metin iOS'a özgü görünümünü kaybederdi.

**11.** `pump()` tek kare çizer. Tema animasyonu henüz bitmemiş olabilir; okunan renk iki tema arasında bir ara değer çıkar ve test rastgele başarısız olabilir.

**12.** Sahte parlaklık ayarı sonraki testlere sızabilir; testlerin sonucu çalışma sırasına bağlı hâle gelir (kırılgan test). Flutter test çerçevesi bu durumda ayrıca uyarı da verir.

**13.** (a) Renkler koda gömülmüş: `Color(0xFF234F1E)` yerine `context.colors.brand`, metin için `context.colors.onBrand`. (b) `#ADADC9` metin rengi olarak kullanılmış; kontrastı yetersiz, bu renk yalnızca kenarlık içindir. Ek olarak `15` ızgara dışında bir boşluk; `AppSpacing.lg` (16) kullanılmalı.

**14.** `extension<AppColors>()` `AppColors?` döndürür; `colors.background` null güvenliği yüzünden derlenmez. Doğrusu `context.colors.background` (kısayol `!`'ı zaten içeriyor).

**15.** Cupertino bu rengi zemin üstündeki metin ve ikonlarda kullanıyor. Karanlık modda `brandText` (`#8CC46F`), koyu zemin üstünde `brand`'den (`#6FAE57`) daha okunaklı.

**16.** Kiremit üstünde krem ≈ 4,1:1 kalıyor ve 4,5 kuralını geçmiyor; beyaz ≈ 4,6:1 ile geçiyor.

---

## Ek B: Kavram sözlüğü

| Terim | Kısaca |
|---|---|
| Widget | Ekrandaki her şeyin yapı taşı; iç içe geçip ağaç oluşturur. |
| `StatelessWidget` | Durumu olmayan, yalnızca `build` ile çizilen widget. |
| `BuildContext` | Widget'ın ağaçtaki adresi; yukarı doğru arama buradan başlar. |
| `ThemeData` | Uygulama genelindeki stil ayarları (Material). |
| `CupertinoThemeData` | iOS bileşenlerinin okuduğu tema. |
| `ThemeExtension` | `ThemeData`'ya kendi alanlarımızı ekleme yolu. |
| `ColorScheme` | Material'ın renk rolleri (`primary`, `onPrimary`, `error`...). |
| `copyWith` | Bazı alanları değişmiş kopya (C# `with`). |
| `lerp` | Doğrusal ara değer: `t`=0 → baş, `t`=1 → son. |
| `DefaultTextStyle` | Altındaki stilsiz metinlere varsayılan stil verir. |
| Sliver | Kaydırılabilir alanın parçası; `CustomScrollView` içinde kullanılır. |
| Hot reload (r) | Kodu durumu kaybetmeden yeniden yükler. |
| Hot restart (R) | Uygulamayı baştan başlatır (durum sıfırlanır). |
| Widget testi | Uygulamayı cihazsız, bellekte çizip doğrulama. |
| `pump` / `pumpAndSettle` | Bir kare çiz / animasyonlar bitene kadar çiz. |
| Kontrast oranı | Metin–zemin parlaklık oranı; en az 4,5:1. |
| 4-pt ızgara | Tüm boşlukların 4'ün katı olması kuralı. |
| Record | Adsız, sabit uzunlukta değer grubu (C# tuple). |
| Extension | Var olan sınıfa dışarıdan üye ekleme (C# extension method). |
