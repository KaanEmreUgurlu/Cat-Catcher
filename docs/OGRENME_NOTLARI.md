# Öğrenme Notları — Cat Catcher

Claude kodu yazar, önemli satırlara `// ÖĞREN:` yorumu bırakır ve her iş parçası için buraya bir bölüm ekler. Kaan inceler, sorar; sonunda test yapılır.

Kodda tüm işaretleri görmek için: `grep -rn "ÖĞREN" app/lib app/test` (VS Code'da Ctrl+Shift+F → `ÖĞREN`).

---

## Sprint 1 · Adım 1 — Tasarım sistemi ve tema (2026-12-10)

### Ne yapıldı?

- `AppColors`'a `onDanger` rolü eklendi (kiremit zemin üstündeki metin).
- `AppTheme` yazıldı: açık ve karanlık `ThemeData`, Material renk şeması ve Cupertino teması tek yerden kuruluyor.
- `main.dart` temaya bağlandı. Uygulama telefonun açık/karanlık ayarını izliyor. Geçici bir "Tema" önizleme sayfası var.
- Şablonla gelen sayaç testi silindi. Yerine iki modda doğru renklerin geldiğini doğrulayan widget testi yazıldı.

### İncelenecek yerler (öncelik sırasıyla)

| # | Yer | Neden önemli |
|---|-----|--------------|
| 1 | `app/lib/main.dart:18` | `CupertinoApp` yerine neden `MaterialApp` seçildi? Tüm uygulamanın temeli. |
| 2 | `app/lib/main.dart:24` | `theme`, `darkTheme` ve `themeMode` karanlık modu nasıl çalıştırıyor? |
| 3 | `app/lib/main.dart:29` | **Tuzak:** sarı çift alt çizgi ve `builder` + `DefaultTextStyle` çözümü. |
| 4 | `app/lib/core/theme/app_theme.dart:43` | `extensions: [c]`, `context.colors`'ın çalışmasını sağlayan satır. |
| 5 | `app/lib/core/theme/app_colors.dart:10` | `ThemeExtension` nedir? `copyWith` ve `lerp` neden zorunlu? |
| 6 | `app/lib/core/theme/app_theme.dart:14` | `ColorScheme` eşlemesi: bizim rollerimiz ile Material'ın rolleri. |
| 7 | `app/lib/core/theme/app_theme.dart:47` | Cupertino'da `primaryColor` için neden `brandText` kullanılıyor? |
| 8 | `app/lib/core/theme/app_theme.dart:32` | Varsayılan stili alıp `copyWith` ile değiştirmek. |
| 9 | `app/lib/core/theme/app_colors.dart:77` | `onDanger` rengi kontrast hesabıyla seçildi. |
| 10 | `app/lib/main.dart:60` | Sliver ve iOS'un büyük başlığı. |
| 11 | `app/test/widget_test.dart` | Widget testi: platform parlaklığını taklit edip temanın rengini okuma. |

### Yeni kavramlar

- **`ThemeData` / `Theme.of(context)`:** Uygulama genelindeki stil ayarları. Widget ağacının en üstüne konur. Alttaki her widget ağaçta yukarı çıkarak onu bulur. C#'taki ortam bağlamına ya da DI'dan alınan bir singleton servise benzer.
- **`BuildContext`:** Bir widget'ın ağaçtaki "adresi". `Theme.of(context)` aramaya bu adresten başlar.
- **`ThemeExtension`:** `ThemeData`'ya kendi alanlarımızı eklemenin resmi yolu. `copyWith`, C#'taki `with` ifadesine karşılık gelir. `lerp` iki tema arasında 0–1 aralığında ara renk üretir. Animasyonlu geçiş bunu kullanır.
- **`ColorScheme`:** Material'ın renk rolleri (`primary`, `onPrimary`, `error`…). `onX`, "X zemininin üstündeki metin" demektir.
- **Kontrast oranı:** İki rengin parlaklık farkı. Normal metin için en az 4,5:1 olmalı (WCAG).
- **Record `(String, Color, Color)`:** C# tuple'ı gibi. `final (a, b, c) = ...` deconstruction'dır.
- **Sliver:** Kaydırılabilir alanın parçası. `CustomScrollView` içine sliver'lar dizilir. Başlığın kaydırmayla küçülmesi gibi efektler buradan gelir.
- **`_` parametresi:** C#'taki discard'ın aynısı.
- **Widget testi:** Uygulamayı cihaz olmadan bellekte çizip doğrulama yapar. `flutter test` ile çalışır.

### Kendin dene

1. Uygulamayı çalıştır: `cd app` → `flutter run`.
2. Karanlık moda geç: Android'de Ayarlar → Ekran → Koyu tema. Ya da geçici olarak `themeMode: ThemeMode.dark` yaz.
3. `builder:` satırını yoruma al, hot restart yap. Sarı çizgileri gör, sonra geri al.
4. Aşağı kaydır, "Tema" başlığının küçülüşünü izle.

### Test soru adayları

- `MaterialApp` yerine `CupertinoApp` kullansaydık `context.colors` neden çalışmazdı?
- `extensions: [c]` satırını silersek ne olur? Hata ne zaman ortaya çıkar, derlemede mi çalışırken mi?
- `lerp` metodu neyi sağlıyor? Hiç çağrıldığını nerede görürüz?
- `onDanger` için açık modda neden krem değil de beyaz seçildi?
- `cupertinoBase.textStyle.copyWith(...)` yerine `TextStyle(color: ...)` yazsaydık ne kaybederdik?
- Cupertino'nun `primaryColor`'ı için `brand` değil `brandText` kullanılmasının sebebi ne?
- `builder` içindeki `DefaultTextStyle` olmasa ekranda ne görürdük, neden?
- Widget testinde `pumpAndSettle` ne işe yarıyor?

### Test sonucu

*(Test yapıldıktan sonra doldurulacak: güçlü konular / tekrar edilecek konular.)*

---

## Sprint 1 · Adım 2 — Veri tabanı şeması (2026-12-11)

### Ne yapıldı?

- `supabase init` ile yerel `supabase/` klasörü kuruldu (`config.toml`).
- Üç migration yazıldı (`supabase/migrations/`) ve `cat-catcher` Supabase projesine (Frankfurt, ref `hglmgfnltftqglxxqlpm`) uygulandı.
  1. `…114952_profiles.sql`: PostGIS, `private` şeması, `profiles` ve kayıt olunca profili oluşturan tetikleyici.
  2. `…115028_cats_and_sightings.sql`: `cats`, `sightings`, gizli konum tablosu `private.sighting_locations`, `create_sighting()` ve `map_regions()` fonksiyonları.
  3. `…115048_social.sql`: `name_suggestions`, `name_votes` (yeni), `follows`, `welfare_reports`.
- Tasarım tablosuna bir tablo eklendi: **`name_votes`**. Bir kişinin bir öneriye yalnızca bir kez oy verebilmesi için gerekli.

### Gizlilik tasarımı (en önemli kısım)

```
İstemci ──create_sighting(foto, lat, lng)──▶ public.sightings        (herkes okur, konum YOK)
                                         └─▶ private.sighting_locations (tam konum + kaba bölge, API'ye kapalı)
İstemci ◀──map_regions()── bölge hücresi + kedi sayısı (yavru/bakıma muhtaç hariç)
```

- **Kural 1:** Tam konum `private` şemasında durur. Bu şema API'ye açık değil ve tabloda RLS politikası da yok, yani iki kat kilitli. İstemci konumu yalnızca yazar. Fonksiyon geriye sadece id döndürür.
- **Kural 3:** `map_regions()`, `is_kitten` ya da `needs_care` alanı true olan kedileri saymaz.
- **Kural 4:** Konum yaklaşık 550 m'lik ızgara hücresinin merkezine yuvarlanır. Haritaya giden tek bilgi hücre ve sayıdır.

### İncelenecek yerler (öncelik sırasıyla)

| # | Yer | Neden önemli |
|---|-----|--------------|
| 1 | `…114952_profiles.sql:50` | RLS'in "varsayılan kapalı" mantığı. Supabase'deki en kritik güvenlik konusu. |
| 2 | `…114952_profiles.sql:37` | GRANT ile RLS'in iki ayrı katman olması ve sütun düzeyinde izin. |
| 3 | `…114952_profiles.sql:61` | `using` ile `with check` farkı ve `(select auth.uid())`. |
| 4 | `…114952_profiles.sql:79` | `security definer` + `search_path = ''`: güçlü ama tehlikeli. |
| 5 | `…115028_cats_and_sightings.sql:165` | `create_sighting()`: istemcinin görülme açabildiği tek yol (stored procedure). |
| 6 | `…114952_profiles.sql:13` ve `…115028_cats_and_sightings.sql:119` | `private` şeması, `geography` tipi ve SRID 4326. |
| 7 | `…115028_cats_and_sightings.sql:144` | Kaba bölge ızgarası: gizlilik ile kullanışlılık arasındaki denge. |
| 8 | `…115028_cats_and_sightings.sql:200` | **Tuzak:** `ST_MakePoint(boylam, enlem)` sırası. |
| 9 | `…115028_cats_and_sightings.sql:212` | Fonksiyonlarda `EXECUTE` izni herkese varsayılan açık gelir. |
| 10 | `…115028_cats_and_sightings.sql:78` | Yabancı anahtarlara indeksi neden elle ekliyoruz? |
| 11 | `…115028_cats_and_sightings.sql:129` | GiST mekânsal indeks. |
| 12 | `…115048_social.sql:16` | İfade üzerine benzersiz indeks (`lower(trim(name))`). |
| 13 | `…115048_social.sql:43` | Oyları sayaç yerine tabloda tutmak. |
| 14 | `…115048_social.sql:128` | Satırlar arası değil, satır içi tutarlılık kontrolü (`check`). |

### Yeni kavramlar

- **Migration:** Şema değişikliğini sıralı SQL dosyası olarak saklamak. EF Core migration'larının elle yazılmış hâli diye düşünebilirsin. Uygulanmış bir migration değiştirilmez; düzeltme için yeni bir dosya yazılır.
- **GRANT ve RLS (iki katman):** GRANT bir rolün tabloya hiç erişip erişemeyeceğini belirler, RLS ise erişince hangi satırları görebileceğini. Supabase yeni projelerde tabloları API'ye otomatik açmıyor. Bu yüzden her tabloda önce tüm izinler kaldırılıyor (`revoke all`), sonra yalnızca gerekenler veriliyor. `grant update (a, b)` sütun düzeyinde izindir: kullanıcı yalnızca o sütunları değiştirebilir.
- **RLS (Row Level Security):** Postgres her sorguya, tablonun politikalarından türetilmiş görünmez bir `WHERE` ekler. Açık olduğu hâlde politikası olmayan işlem reddedilir. SQL Server'daki security policy'nin karşılığı.
- **`anon` / `authenticated`:** Supabase'in iki istemci rolü: giriş yapmamış ve giriş yapmış kullanıcı. Politikalarımız yalnızca `authenticated` için yazıldı. Giriş yapmamış biri hiçbir şey göremez.
- **`auth.uid()`:** İsteği yapan kullanıcının id'si. İstemcinin gönderdiği JWT'den okunur, istemci bunu taklit edemez.
- **`security definer`:** Fonksiyon, çağıranın değil sahibinin yetkisiyle çalışır. SQL Server'daki `EXECUTE AS OWNER` ile aynı. RLS'i aştığı için içindeki her kontrolü bizim yazmamız gerekir.
- **RPC:** `public` şemadaki fonksiyonlar API'den `supabase.rpc('ad', params: {...})` ile çağrılabilir.
- **PostGIS `geography`:** Dünya yüzeyindeki nokta. Mesafeler metre cinsinden hesaplanır. 4326, GPS'in kullandığı koordinat sistemidir. SQL Server'daki `geography` tipinin karşılığı.
- **text + check ile enum:** Değer listesini sonradan değiştirmek kolay olsun diye Postgres `enum` tipi yerine tercih edildi.

### Bilinçli bırakılan açıklar (sonraki adımlarda)

- Kullanıcı kendi `sightings` kaydında yalnızca eşleştirme sütunlarını (`cat_id`, `status`, `match_decision`, `model_version`) yazabiliyor (sütun izni). Ama bu sütunlara istediği değeri yazabiliyor, örneğin herhangi bir kediyi seçebiliyor. Eşleştirme akışı (Sprint 3) gelince bu yazma işi de bir fonksiyona taşınacak.
- `cats.is_kitten` ve `needs_care` alanlarını şimdilik kimse güncelleyemiyor. Refah akışında (Sprint 6) bir yöntem eklenecek.
- Kayıt sırasında geçersiz bir `username` gönderilirse `check` kısıtı yüzünden kayıt tümüyle başarısız olur. Bu yüzden kayıt ekranı adı önceden doğrulayacak.
- Fotoğraflar için Storage bucket'ı Sprint 2'de eklenecek.

### Uygulama ve doğrulama (2026-12-11)

**Dosya adları değişti.** Supabase MCP, migration'ları kendi zaman damgasıyla kaydediyor. Yerel dosyalar uzak kayıtla aynı adı taşısın diye yeniden adlandırıldı. Aksi hâlde ileride `supabase db push` komutu bunları "uygulanmamış" sanıp ikinci kez çalıştırmaya kalkardı.

**Gizlilik testi:** `supabase/tests/gizlilik_testi.sql`. Sahte bir kullanıcı oluşturuyor, onun yetkisiyle işlem yapıyor, sonunda her şeyi geri alıyor. 11 kontrolün hepsi geçti:

| # | Kontrol | Sonuç |
|---|---|---|
| 1 | Kayıt olunca profil oluşuyor mu? (`Test_Kedi` → `test_kedi`) | ✓ |
| 2 | `create_sighting()` yalnızca id döndürüyor mu? | ✓ |
| 3 | Kullanıcı tam konum tablosunu okuyabiliyor mu? | ✓ reddedildi |
| 4 | `sightings` tablosuna doğrudan insert | ✓ reddedildi |
| 5 | `photo_path` güncelleme (sütun izni yok) | ✓ reddedildi |
| 6 | Normal kedi haritada görünüyor mu? | ✓ 1 bölge |
| 7 | Kullanıcı `legend_score` değiştirebiliyor mu? | ✓ reddedildi |
| 8 | Yavru kedi haritada gizleniyor mu? (kural 3) | ✓ 0 bölge |
| 9–10 | Giriş yapmamış kullanıcı veri ya da harita görebiliyor mu? | ✓ reddedildi |
| 11 | 40.98712, 29.02534 → 40.9875, 29.0258 (kaba bölge) | ✓ |

**Denetim (advisors) sonuçları:**

- *Güvenlik · INFO · "RLS açık ama politika yok"* (`private.sighting_locations`): **Bilinçli.** Bu tabloyu kimsenin okuyamaması istenen davranış.
- *Güvenlik · WARN · "Giriş yapmış kullanıcı SECURITY DEFINER fonksiyon çalıştırabiliyor"* (`create_sighting`, `map_regions`): **Bilinçli.** İkisi de istemcinin çağırması için yazıldı. İçlerinde `auth.uid()` kontrolü var, `anon` rolünün çalıştırma izni yok. Daha sıkı bir yol da var: gövdeyi `private` şemasına taşıyıp `public`'te yalnızca `security invoker` bir sarmalayıcı bırakmak. Sprint 3'te eşleştirme fonksiyonu yazılırken bu kalıba geçilebilir.
- *Performans · INFO · "İndekssiz yabancı anahtar"* (`cats.discovered_by`, `name_suggestions.user_id`): **Gerçek eksik.** Migration 2'de "yabancı anahtara indeksi elle ekle" diye ÖĞREN notu yazdığım hâlde bu ikisini atlamışım. Denetim aracının değerini gösteren iyi bir örnek. Düzeltmesi 4. migration'da (`…121752_fk_indexes.sql`, uygulandı); uygulanmış dosyalar değiştirilmedi. Yeniden çalıştırılan denetimde bu uyarı kayboldu.
- *Performans · INFO · "Kullanılmayan indeks"*: Veri tabanı boş olduğu için normal. Gerçek kullanım başlayınca anlam kazanır.

### Test soru adayları

- `alter table … enable row level security` satırını unutursak, politikalar yazılmış olsa bile ne olur?
- `using` ile `with check` arasındaki fark nedir? Update politikasında `with check` olmasaydı kullanıcı neyi yapabilirdi?
- `create_sighting` neden `security definer`? `search_path = ''` olmasaydı nasıl bir saldırı mümkün olurdu?
- Tam konumu `sightings` tablosunda tutup yalnızca sütun iznini kapatmak yerine neden ayrı bir tablo kullandık?
- `revoke execute … from public, anon` satırı silinirse ne olur?
- Bir tabloda RLS açık ve politikalar doğru, ama `grant select` yok. İstemci sorgu atınca ne olur?
- `welfare_reports` için neden `grant update` yerine `grant update (status, resolved_at)` yazdık?
- `ST_MakePoint(p_lat, p_lng)` yazsaydık İstanbul'daki bir kedi haritada nereye düşerdi?
- `follows` tablosunda select politikası neden herkese değil de yalnızca sahibine açık?
- Uzak projeye uygulanmış bir migration'da hata bulunca neden dosyayı düzenlemek yerine yeni bir migration yazıyoruz?
- Gizlilik testi neden sonunda bilerek hata fırlatıyor?
- `name_votes` yerine `name_suggestions` tablosuna bir `vote_count` sütunu ekleseydik ne kaybederdik?

### Test sonucu

*(Test yapıldıktan sonra doldurulacak.)*

---

## Sprint 1 · Adım 3 — Giriş/kayıt, mimari ve l10n (2026-12-11)

### Alınan kararlar

- **Mimari: MVVM + provider.** Flutter takımının resmî önerisi. Ekran (View) yalnızca çizer. Durum ve davranış ViewModel'de (`ChangeNotifier`) durur. Veriye Repository üzerinden erişilir. WPF'teki MVVM ile aynı fikir.
- **Giriş yolu: e-posta + şifre.** Apple ve Google ile giriş beta öncesinde birlikte eklenecek. App Store, Google girişi sunan bir uygulamada Apple girişini de zorunlu tutuyor.

### Ne yapıldı?

- **l10n:** `app/l10n.yaml`, `lib/l10n/app_tr.arb` (şablon) ve `app_en.arb`. Arayüzde koda gömülü metin yok.
- **Supabase bağlantısı:** `.env` dosyasından `--dart-define-from-file` ile okunuyor. VS Code'da F5 bunu otomatik yapıyor (`.vscode/launch.json`).
- **Veri katmanı:** `AuthRepository` (arayüz) ve `SupabaseAuthRepository` (gerçek uygulama).
- **Ekranlar:** `SignInScreen`, `SignUpScreen` (doğrulama e-postası bilgisiyle birlikte) ve geçici `HomeScreen`. `AuthGate` oturuma göre ekranı seçiyor.
- **Ortak bileşenler:** `PrimaryButton` (titreşimli), `AppTextField`, `ErrorText`.
- **Testler (17, hepsi geçiyor):** ViewModel birim testleri ve widget testleri. Hepsi `FakeAuthRepository` ile çalışıyor, internete çıkmıyor.
- **Migration 5 (`is_username_available`):** Uygulandı. Giriş yapmamış kullanıcıyla denendi: ad boşken `true`, alınınca `false` (`Tarcin_Fan ` → `tarcin_fan` eşleşmesi dahil).
- **Geçici `ThemePreviewPage` silindi.** Adım 1 notlarındaki `main.dart:…` referansları artık `app.dart` içinde (`MaterialApp`, `builder`). `CALISMA_KILAVUZU.md`, Adım 1'in hâlini anlatıyor.

### Katmanlar

```
SignInScreen (View) ──watch──▶ SignInViewModel ──▶ AuthRepository (arayüz)
                                                      ├─ SupabaseAuthRepository  (uygulama)
                                                      └─ FakeAuthRepository      (testler)
```

### İncelenecek yerler (öncelik sırasıyla)

| # | Yer | Neden önemli |
|---|-----|--------------|
| 1 | `app/lib/ui/auth/view_models/sign_in_view_model.dart:7` | ViewModel ve `ChangeNotifier` (INotifyPropertyChanged karşılığı). |
| 2 | `app/lib/data/repositories/auth_repository.dart:5` | Arayüz + iki uygulama: test edilebilirliğin temeli. |
| 3 | `app/lib/ui/auth/widgets/sign_in_screen.dart:19` | Provider'ın `watch` / `read` kuralı. |
| 4 | `app/lib/ui/auth/view_models/sign_in_view_model.dart:73` | **Tuzak:** dispose edilmiş ViewModel'e `notifyListeners()`. |
| 5 | `app/lib/ui/auth/widgets/sign_up_screen.dart:59` | **Tuzak:** `await` sonrası `context.mounted` kontrolü. |
| 6 | `app/lib/app.dart:60` | Stream'i neden `initState`'te bir kez alıyoruz? |
| 7 | `app/lib/ui/auth/widgets/sign_up_screen.dart:18` | `ChangeNotifierProvider` ile bağımlılık enjeksiyonu. |
| 8 | `app/lib/data/repositories/supabase_auth_repository.dart:43` | `user_metadata` yetki kararında asla kullanılmaz. |
| 9 | `app/lib/core/config/env.dart:5` | Anahtarlar derlemede gömülüyor; publishable key neden gizli değil? |
| 10 | `app/lib/ui/core/widgets/error_text.dart:7` | Kontrast kuralı yüzünden hata metni kiremit değil. |
| 11 | `app/lib/ui/auth/widgets/auth_messages.dart:6` | Kapsayıcı (exhaustive) switch: çevirisi unutulan hata kalmaz. |
| 12 | `app/lib/ui/auth/view_models/auth_validators.dart:10` | İstemci ve veri tabanı kuralları aynı olmalı. |
| 13 | `supabase/migrations/…_username_available.sql:7` | Neden tablo izni değil de dar bir fonksiyon? |
| 14 | `app/test/fakes/fake_auth_repository.dart:6` | Fake nedir, testte neden gerçek Supabase kullanılmaz? |

### Yeni kavramlar

- **MVVM:** View, ViewModel ve Model ayrımı. ViewModel'de `BuildContext` yoktur, bu yüzden düz birim testiyle test edilir.
- **`ChangeNotifier` / `notifyListeners()`:** C#'taki `INotifyPropertyChanged` ve `PropertyChanged?.Invoke(...)` ikilisinin karşılığı.
- **provider:** Nesneleri widget ağacına koyup alttaki widget'lardan erişmeyi sağlar; Flutter'daki DI karşılığı. `watch` abone olur (build içinde), `read` bir kez alır (olaylarda).
- **Stream:** Zaman içinde gelen olaylar (C#'ta `IObservable<T>` / `IAsyncEnumerable<T>`). `StreamBuilder` her yeni değerde yeniden çizer.
- **`mounted`:** Widget hâlâ ekranda mı? `await` sonrasında `context` kullanmadan önce bakılır.
- **l10n / ARB:** Metinler JSON benzeri `.arb` dosyalarında durur. Flutter bunlardan tip güvenli bir `AppLocalizations` sınıfı üretir (C#'taki `.resx`).
- **`--dart-define-from-file`:** Derleme anında değer verme. `String.fromEnvironment` ile okunur.
- **Private named parameter (Dart 3.12):** `{required this._repo}`. Alan özel, ama çağıran taraf `repo:` yazar.

### Kendin dene

1. `flutter test` ile 17 testin geçtiğini gör.
2. VS Code'da F5 ile çalıştır. Kayıt ol, e-postadaki bağlantıya tıkla, giriş yap.
3. Telefonun dilini İngilizce yap: metinler değişmeli.
4. `auth_messages.dart` dosyasındaki bir satırı sil ve `dart analyze` çalıştır: derleyici eksik durumu yakalamalı.

### Bilinen eksikler

- Şifre sıfırlama yok (beta öncesi).

### Ek: Paket kimliği ve doğrulama bağlantısı (deep link)

- **Paket kimliği eşitlendi.** Android `com.kaan.cat_catcher`, iOS `com.kaan.catCatcher` idi; ikisi de **`com.kaan.catcatcher`** oldu (macOS ve Linux dahil). Mağazaya çıktıktan sonra değiştirilemediği için şimdi yapıldı. Android'deki Kotlin klasörü de taşındı. Android'de görünen ad `cat_catcher` iken "Cat Catcher" yapıldı.
- **Deep link:** Kayıtta Supabase'e `emailRedirectTo: com.kaan.catcatcher://login-callback` veriliyor. Android'de `intent-filter`, iOS'ta `CFBundleURLTypes` bu adresi uygulamaya bağlıyor. Bağlantı uygulamayı açınca `supabase_flutter` oturumu kendisi açıyor.
- **Android internet izni** eklendi. Geliştirme derlemesinde otomatik gelir, sürüm derlemesinde yazılmazsa uygulama Supabase'e bağlanamaz.
- **İncele:** `app/lib/data/repositories/supabase_auth_repository.dart:10`. Adresin aynı olması gereken dört yer.
- **Test için:** Kaan'ın ilk hesabı, e-postası beklenmeden veri tabanında elle doğrulandı (`email_confirmed_at`). Yalnızca geliştirme kolaylığı içindir.

### Test soru adayları

- Deep link adresi Supabase Dashboard'daki "Redirect URLs" listesinde olmasaydı bağlantı nereye giderdi? Supabase neden böyle bir liste tutuyor?
- ViewModel neden `BuildContext` almıyor? Alsaydı test yazarken ne olurdu?
- `context.watch` yerine `context.read` kullansaydık giriş ekranında ne bozulurdu?
- `_notifyIfAlive` olmasaydı hangi durumda hata alırdık?
- `AuthGate` içinde `stream: _authRepository.signedInChanges` ifadesi doğrudan `build`'e yazılsaydı ne olurdu?
- Publishable key uygulamanın içinde duruyor. Biri bu anahtarı alırsa ne yapabilir, ne yapamaz?
- `isUsernameAvailable` kontrolü yapıldığı hâlde kayıt neden yine "kullanıcı adı alınmış" hatası verebilir?
- `AuthFailure` enum'una yeni bir değer eklersek derleyici nerede uyarır?

### Test sonucu

*(Test yapıldıktan sonra doldurulacak.)*

---

## Sprint 2 · Adım 1 — Fotoğraf, konum ve yükleme (2026-12-11)

### Alınan kararlar
- **Eşleştirme servisi:** Bulutta, ücretsiz katmanda çalışacak. Kodu Claude yazacak (FastAPI + DINOv2), arkadaşın inceleyecek.
- **Parmak izleri (embedding):** Supabase'de, pgvector ile saklanacak. Konum filtresi ile görüntü benzerliği tek SQL sorgusunda birleşebilecek; bu, tezdeki "konum filtresinin katkısı" deneyi için önemli.
- Eşleştirme bir sonraki adım. Bu adım yalnızca "fotoğraf güvenli şekilde sunucuya ulaşsın" kısmı.

### Ne yapıldı?
- **Migration 6** (`supabase/migrations/20261211133301_sightings_storage.sql`): fotoğraflar için özel (private) bir Storage alanı ve üç RLS politikası. Uygulandı; yükleme politikaları sahte kullanıcıyla denendi (kendi klasörü izinli, başkasınınki reddedildi).
- `PhotoService`: kamera/galeri, ardından EXIF silme ve küçültme (uzun kenar en fazla 1600 px, JPEG %85).
- `LocationService`: izin sorma ve anlık konum.
- `SightingRepository`: önce fotoğrafı yükler, sonra `create_sighting` RPC'sini çağırır.
- `CaptureViewModel` + `CaptureScreen`: "Kedi yakala" ekranı. Ana ekrana bir buton eklendi.
- iOS izin metinleri (kamera, fotoğraflar, konum) ve Android konum izinleri.
- 6 yeni ViewModel testi. Toplam 23 test geçiyor.

### İncelenecek yerler (öncelik sırasıyla)
| Yer | Neden önemli |
|---|---|
| `app/lib/data/services/photo_service.dart:36` | **Gizlilik kuralı 2.** EXIF burada, tek bir yerde siliniyor. `keepExif: true` yapılırsa fotoğrafın içindeki GPS koordinatı sunucuya gider. |
| `supabase/migrations/20261211133301_sightings_storage.sql:20` | Kullanıcı yalnızca kendi id'sinin klasörüne yükleyebilir. |
| `supabase/migrations/20261211133301_sightings_storage.sql:31` | Okuma var, listeleme yok: dosya adını bilmeyen, bucket'taki fotoğrafları gezemez. |
| `app/lib/data/repositories/sighting_repository.dart:57` | Konum yalnızca RPC'ye gider; geriye sadece id döner (kural 1). |
| `app/lib/data/repositories/sighting_repository.dart:66` | Telafi adımı: kayıt açılamazsa yüklenen fotoğraf silinir. Veri tabanı ile Storage arasında ortak bir transaction yok. |
| `app/lib/ui/capture/view_models/capture_view_model.dart:11` | Birden çok `bool` yerine tek bir `enum`: imkânsız durumlar yazılamaz. |
| `app/lib/ui/capture/widgets/capture_screen.dart:60` | Exhaustive switch: yeni bir adım eklenirse derleyici uyarır. |
| `app/lib/data/services/location_service.dart:35` | `deniedForever` olunca uygulama artık izin soramaz; kullanıcıyı Ayarlar'a yönlendirmek gerekir. |
| `app/lib/app.dart:36` | `MultiProvider`: servisler uygulamanın tepesinde, ekranlar `context.read<T>()` ile alıyor. |

### Yeni kavramlar
- **EXIF:** JPEG dosyasının içinde saklanan bilgiler: çekim saati, cihaz modeli ve **GPS koordinatı**. Fotoğrafı "yeniden kodlamak" (sıkıştırıp yeni JPEG üretmek) ve EXIF'i kopyalamamak, bu bilgilerin hepsini siler.
- **Storage ve RLS:** Supabase Storage'daki her dosya, `storage.objects` tablosunda bir satırdır. Erişimi diğer tablolardaki gibi RLS politikaları belirler. `private` bucket'ta herkese açık bir adres yoktur.
- **Telafi işlemi (compensating action):** İki ayrı sistem (Storage ve veri tabanı) tek bir transaction'da birleşemez. İkinci adım başarısız olursa birincinin etkisini elle geri alırız. C#'ta dağıtık işlemlerdeki "saga" kalıbının en basit hâli.
- **Exhaustive switch:** Dart 3'te `enum` üzerinde switch ifadesi tüm değerleri kapsamak zorundadır. C#'taki switch expression'a benzer, ama eksik dalı hata olarak verir.

### Bilinen eksikler
- Galeriden seçilen eski bir fotoğrafta konum, çekildiği yer değil **şu anki** konumdur. Test aşamasında kabul edildi.
- iOS izin metinleri şimdilik yalnızca Türkçe. İngilizce için `InfoPlist.strings` dosyası gerekiyor.
- Yüklenen fotoğraf henüz eşleştirmeye gönderilmiyor; görülmenin durumu `pending` olarak kalıyor.
- Uygulama gerçek bir cihazda denenmedi.

### Test soru adayları
- `photo_service.dart`'ta `keepExif: false` satırını silersek ne olur? (İpucu: varsayılan değere bak.) Peki `true` yaparsak?
- Storage politikasında `allow_any_operation` kısmını silersek kullanıcı ne yapabilir hâle gelir?
- `capture()` içinde konum fotoğraftan önce alınsaydı kullanıcı açısından ne değişirdi?
- `create_sighting` başarısız olunca yüklenen fotoğrafı neden siliyoruz? Silmeseydik ne olurdu?
- `CaptureStep` yerine `isLoading`, `isUploading` ve `hasError` diye üç `bool` kullansaydık hangi hatalı durum mümkün olurdu?

---

## Sprint 2 · Adım 2 — Eşleştirme servisi ve parmak izleri (2026-12-11)

### Ne yapıldı?
- **Colab defteri** projeye girdi: `service/notebooks/kedi_tanima_testi.ipynb` (çıktılarıyla; tezde kanıt).
- **Eşleştirme servisi** (`service/`, Python + FastAPI): defterdeki görüntü işleme hattının birebir kopyası, `/health`, `/match`, `/register`. Hugging Face Spaces'e kurulmak üzere Dockerfile hazır.
- **Migration 7:** pgvector, `private.sighting_embeddings` tablosu ve yalnızca servisin çağırabildiği üç fonksiyon.
- **Sözleşme v0.2** (`docs/eslestirme_api.md`): `/match` artık yalnızca `sighting_id` alıyor; kimlik doğrulama, yeni hata kodları, ilk eşikler.
- 20 servis testi (gerçek model ve Supabase yerine sahteleri).

**Migration 7 uygulandı ve test edildi** (`supabase/tests/eslestirme_testi.sql`, sahte kullanıcılar, sonunda her şey geri alınıyor). 12 kontrolün hepsi geçti:

| # | Kontrol | Sonuç |
|---|---|---|
| 1–2 | Uygulama kullanıcısı servis fonksiyonlarını çağıramıyor, parmak izlerini okuyamıyor | ✅ reddedildi |
| 3 | Boş galeride aday yok (→ `new_cat`) | ✅ 0 aday |
| 4–5 | Tarçın 200 m yakında, Pamuk aynı vektörle 13 km uzakta → yalnızca Tarçın gelir | ✅ Tarçın, puan 0,950 |
| 6 | Farklı model sürümüyle kaydedilmiş parmak izleri karşılaştırılmıyor | ✅ 0 aday |
| 7 | Yarıçap 20 km yapılınca Pamuk da geliyor (filtrenin gerçekten çalıştığının kanıtı) | ✅ 2 aday |
| 8 | B kullanıcısı A'nın görülmesini eşleştiremiyor | ✅ reddedildi |
| 9–11 | `/match` olmadan register, olmayan kedi, olmayan görülme | ✅ anlamlı hata kodları |
| 12 | Kullanıcı `sightings.cat_id`'yi değiştirse de galeri etkilenmiyor | ✅ |

Testte gerçek model yerine elle kurulmuş vektörler var: `[cos a, sin a, 0, …]` ile `[1, 0, …]` arasındaki benzerlik tam olarak `cos a`. Böylece beklenen puan (0,95) önceden biliniyor.

**Henüz yapılmayan:** Servis hiçbir yere kurulmadı; gerçek model bu bilgisayarda hiç çalıştırılmadı. Uygulama tarafı (`HttpMatchingService`) bir sonraki adım.

### İncelenecek yerler
| Yer | Neden önemli |
|---|---|
| `service/app/pipeline.py:75` | `Resize((224, 224))` kediyi kareye uzatıyor. "Hata" gibi görünüyor ama defter de böyle yaptı; düzeltmek sonuçları defterle karşılaştırılamaz yapar. |
| `service/app/pipeline.py:96` | Defterden **tek bilinçli fark**: kedi bulunamazsa defter tam kareyi kullanıyordu, servis `no_cat` diyor. |
| `service/app/pipeline.py:16` | `MODEL_VERSION`: ön işlemede tek bir ayar değişirse bu da değişmeli, yoksa farklı uzaylardaki vektörler karşılaştırılır. |
| `service/app/supabase_gateway.py:49` | Kullanıcı kimliği **gövdeden değil**, JWT'nin Supabase'e doğrulatılmasından geliyor. |
| `service/app/supabase_gateway.py:39` | Gizli anahtar RLS'i aşar; yalnızca sunucuda durur. |
| `supabase/migrations/20261211183543_cat_embeddings.sql:17` | Galeri, kullanıcının yazabildiği `sightings.cat_id`'ye değil, servisin yazdığı kendi `cat_id`'sine bakıyor. |
| `supabase/migrations/…cat_embeddings.sql:75` | Fotoğraf adresi istemciden alınmıyor (SSRF). |
| `supabase/migrations/…cat_embeddings.sql:128–150` | Konum filtresi ve benzerlik tek SQL sorgusunda; tam konum fonksiyondan hiç çıkmıyor. |
| `supabase/migrations/…cat_embeddings.sql:189` | `public` şemasında ama yalnızca `service_role` çalıştırabiliyor. |
| `service/app/main.py:69` | Neden `async def` değil de `def`? |

### Yeni kavramlar
- **Embedding (parmak izi):** Resmi özetleyen sabit uzunlukta sayı dizisi (burada 384). Benzer kediler → benzer yönü gösteren vektörler. C#'ta `float[384]` gibi düşün; karşılaştırma iki dizinin çarpımı.
- **Kosinüs benzerliği / uzaklığı:** Benzerlik = iki vektör arasındaki açının kosinüsü (1 = aynı yön). pgvector'ün `<=>` operatörü **uzaklık** verir: `benzerlik = 1 - uzaklık`.
- **L2 normalizasyon:** Vektörün uzunluğunu 1'e eşitlemek. Sonrasında kosinüs benzerliği düz bir çarpıma dönüşür.
- **pgvector:** Postgres'e `vector` tipi ekleyen eklenti. Konum filtresi (PostGIS) ile aynı `WHERE` içinde kullanılabildiği için ayrı bir vektör veri tabanına gerek kalmadı.
- **Kesin arama vs. HNSW:** HNSW büyük tablolarda hızlı ama *yaklaşık* sonuç verir. Biz önce 1,5 km'ye daraltıp kalanı tek tek karşılaştırıyoruz: kesin ve tezde tekrarlanabilir.
- **SSRF (Server-Side Request Forgery):** Sunucunun, kullanıcının verdiği bir adrese istek atması. Saldırgan iç ağdaki adresleri verip sunucuyu kendi adına çalıştırabilir. Çözüm: adresi istemciden almamak.
- **Bağımlılık enjeksiyonu (Python):** `create_app(embedder=..., gateway=...)`. C#'taki constructor injection'ın aynısı; testler sahtelerini veriyor.
- **Protocol (Python):** C#'taki `interface`. `Embedder` ve `Gateway` birer Protocol; sahteler aynı metotları sağladığı sürece yerine geçebilir.

### Bilerek açık bırakılanlar
- **Eşikler kolay testten:** Gerçek İstanbul fotoğraflarıyla, "farklı gün" testiyle yeniden ölçülecek (tez deneyi).
- **Arka plan:** Defter, modelin kediden çok arka plana baktığını gösteriyordu. Segmentasyon (yalnızca kedi pikselleri) tezdeki araştırma sorusu.
- **Yavru/hasta kediler:** Eşleştirme adaylarında gösteriliyor; aday listesi kullanıcının kendi konumuna yakın kedileri verdiği için yeni bir konum sızdırmıyor, ama Sprint 3'te ekran tasarlanırken yeniden bakılmalı.
- **`ultralytics` AGPL-3.0:** Depo herkese açık kaldığı sürece sorun yok (`service/README.md`).

### Test için soru adayları
1. `MODEL_VERSION`'ı değiştirmeden kırpma payını %10'dan %20'ye çıkarsak ne olur?
2. Servis neden fotoğrafın adresini ve konumu uygulamadan almıyor? İki ayrı sebep söyle.
3. `1 - (a <=> b)` neden var? `<=>` tek başına ne döndürür?
4. Kullanıcı `sightings.cat_id`'yi başka bir kediye çevirirse eşleştirme galerisi bozulur mu? Neden?
5. `/match` çağrılmadan `/register` çağrılırsa ne olur, hangi satır bunu yakalar?
6. Testler neden torch kurmadan çalışabiliyor?
