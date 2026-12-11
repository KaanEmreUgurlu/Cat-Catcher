# CLAUDE.md — Cat Catcher

İstanbul sokak kedilerini fotoğraflayıp yeniden tanıyan (re-identification) bir Flutter + Supabase mobil uygulaması. Bitirme tezi (bireysel proje); teslim Haziran 2027.

- **Uygulamanın adı:** Cat Catcher. Mağaza adı: "Cat Catcher: Istanbul Street Cats"
- **Slogan:** "Catch the moment, not the cat." / "Kediyi değil, anı yakala." Uygulamadaki "yakalama" her zaman fotoğrafla anı yakalamak demektir; kedilere zarar ya da müdahale çağrıştıran ifadeler kullanma.
- **Flutter proje adı:** `cat_catcher` · **Paket kimliği öneki:** `com.kaan`

Ayrıntılı bağlam, kararlar ve takvim: `docs/DEVIR_NOTU.md`. Model servisiyle sözleşme: `docs/eslestirme_api.md`.

## Çalışma şekli: ÖĞRETMEN MODU (önemli)

Kaan bu projeyi yaparken öğreniyor. Kodun büyük kısmını kendisi yazacak. Arka planı C# ve veri tabanları; Flutter'a yeni sayılır.

- Türkçe konuş.
- **Tam çözüm yazma.** Önce yaklaşımı ve kavramı açıkla, sonra ipucu ver ya da boşlukları doldurulacak (`// TODO`) bir iskelet göster. Kodu Kaan yazsın.
- Tam kodu yalnızca Kaan açıkça "sen yaz" derse yaz. Yazdığında da her bölümün ne yaptığını açıkla.
- Kaan kod yazdığında incele: hataları, riskleri ve daha iyi yolları göster, ama düzeltmeyi ona bırak.
- Hata mesajlarını kendisi yorumlamaya çalışsın; önce "sence neden olabilir?" diye sor.
- Yeni bir kavram (RLS, PostGIS, stream, migration, widget ağacı vb.) ilk geçtiğinde 2–3 cümleyle açıkla. Mümkünse C# veya SQL'deki karşılığıyla benzetme yap.

## Arayüz: iOS öncelikli, premium his

Hedef kitlenin çoğu iOS kullanıcısı. Uygulama iOS'ta Android uygulaması gibi görünmemeli.

- iOS'ta **Cupertino** bileşenlerini kullan (`CupertinoTabBar`, `CupertinoNavigationBar`, iOS tarzı alt paneller, `CupertinoSwitch` vb.). Varsayılan Material bileşenlerini iOS'ta olduğu gibi bırakma.
- Yüzen paneller ve tab bar için buzlu cam efekti: `BackdropFilter` + yarı saydam zemin.
- Önemli dokunuşlarda titreşim geri bildirimi (`HapticFeedback`).
- Yazı tipi: platformun sistem fontu (iOS'ta SF Pro otomatik gelir). SF Pro dosyasını projeye gömme.
- Büyük, kalın sayfa başlıkları; yumuşak, marka yeşiline çalan gölgeler; yüksek köşe yuvarlaklığı.
- **Karanlık mod zorunlu.** Her ekran iki modda da tasarlanır; renkleri asla koda gömme, temadan oku.
- Referans tasarım: Keşfet (harita) ekranı, açık ve karanlık mod. Bağlantı `docs/DEVIR_NOTU.md` bölüm 5'te.

## Tasarım sistemi

`lib/core/theme/` altında `AppColors`, `AppRadius`, `AppSpacing`, `AppTheme`. Sabit renk ya da boşluk değeri yazma, tasarım sistemini kullan.

| Rol | Açık mod | Karanlık mod |
|---|---|---|
| Ana marka (buton, vurgu) | `#234F1E` | `#6FAE57` (üstünde metin `#0E140D`) |
| Marka rengindeki metin/ikon | `#234F1E` | `#8CC46F` |
| İkincil yeşil | `#466D1D` | — |
| Vurgu: efsane, rozet, ödül (kehribar) | `#E9A23B` | `#F0B04F` |
| Kehribar üstündeki metin | `#1C211B` | `#1C211B` |
| Uyarı: yaralı, acil (kiremit) | `#C4513A` | `#E37A62` |
| Ana metin | `#1C211B` | `#EEF0EA` |
| İkincil metin | `#6B5E6E` | `#ABA1AD` |
| Zemin | `#F6F1E7` | `#141A15` |
| Kenarlık, pasif öğe (metin için kullanma) | `#ADADC9` | `rgba(255,255,255,0.08)` |

Okunabilirlik kuralı: metin kontrastı en az 4,5:1. `#ADADC9` ve `#7C6E7F` küçük metinde kullanılmaz.

## Mimari

- **Klasör yapısı (monorepo):** `app/` (Flutter), `service/` (FastAPI eşleştirme servisi), `supabase/` (migration'lar), `docs/`.
- **Supabase:** Auth, Postgres + PostGIS, Storage, ileride pgvector. Şema değişiklikleri yalnızca migration ile yapılır.
- **Paketler:** `flutter_map`, `geolocator`, `image_picker`, FCM.
- **Eşleştirme:** Uygulama yalnızca soyut `MatchingService` arayüzüyle konuşur (`MockMatchingService` → ileride `HttpMatchingService`). Sözleşme dışına çıkma; değişiklik gerekirse önce `docs/eslestirme_api.md` güncellenir.
- **Dil:** Türkçe ve İngilizce (l10n). Arayüz metinlerini koda gömme.
- **Gizli bilgiler:** Supabase anahtarları `.env` dosyasında durur; `.env` asla commit edilmez.

## Claude araçları (skill ve MCP)

Kullanıcı düzeyinde kurulu resmî eklentiler: `dart-and-flutter` (Flutter takımı: Flutter/Dart skill'leri ve Dart MCP sunucusu), `supabase` ve `postgres-best-practices` (Supabase).

- **Veri tabanı işinden önce** (tablo, migration, RLS, index, PostGIS, trigger, fonksiyon) `supabase` ve `supabase-postgres-best-practices` skill'lerini yükle. Gizlilik kuralları RLS'e dayandığı için bu adım atlanmaz. Supabase skill'indeki istemci örnekleri JS içindir; Flutter tarafında `supabase_flutter` paketi kullanılır.
- **Flutter işlerinde** ilgili resmî skill'i kullan: l10n → `flutter-setup-localization`, widget testi → `flutter-add-widget-test`, layout hatası → `flutter-fix-layout-issues`, mimari → `flutter-apply-architecture-best-practices`. Skill'ler Material örnekleri verse de bu dosyadaki iOS/Cupertino ve tasarım sistemi kuralları önceliklidir.
- **Arayüz işlerinde** kullanıcı düzeyindeki `mobile-design` skill'inden dokunma, performans ve iOS (HIG) ilkeleri için yararlan. Skill'in "önce sor" listesindeki platform (iOS öncelikli), framework (Flutter) ve gezinme (`CupertinoTabBar`) soruları bu dosyada yanıtlı; yeniden sorma. Skill'in genel renk ve tipografi önerileri yerine bu dosyadaki tasarım sistemi ve sistem fontu kuralı geçerlidir.
- **Hot reload (Flutter'ın resmî kuralı):** `app/lib/` altındaki bir `.dart` dosyasını değiştirdikten sonra, çalışan bir uygulama varsa Dart MCP sunucusunun `dtd` aracıyla ona bağlan ve:
  - arayüz (`build` metotları dahil) ya da basit bir metot değiştiyse `hot_reload`,
  - `main()`, `initState`, global/statik durum ya da temel mantık değiştiyse `hot_restart` çalıştır.
  - `lib/` dışındaki dosyalarda (`test/`, `integration_test/` vb.) ve yalnızca yorum/boşluk değişikliğinde tetikleme.
- Dart kodu değiştikten sonra `analyze_files` (ya da `dart analyze`) ile yeni uyarı kalmadığını kontrol et.

## Kesin kurallar (gizlilik)

1. **Tam konum asla istemciye gönderilmez.** Tam koordinat yalnızca veri tabanında kalır; uygulama kaba bölge veren görünümden okur. Bu kural RLS ile korunur.
2. **Fotoğraflar yüklenmeden önce EXIF bilgisi silinir** (içinde GPS koordinatı var).
3. Yavru ve hasta kedilerin konumu hiç gösterilmez.
4. Haritada kediler nokta olarak değil, sayı rozetli **bölgeler** olarak gösterilir.
5. Kapsam yalnızca kediler; sokak köpekleri kapsam dışı.

## Ana tablolar

`profiles`, `cats`, `sightings`, `name_suggestions`, `follows`, `welfare_reports`. Ayrıntılar: `docs/DEVIR_NOTU.md` bölüm 8.

## Sorumluluk

- Proje resmi olarak **bireysel**; tasarım, kod ve deneylerin sorumluluğu Kaan'da.
- Model ve eşleştirme servisi (`service/`) için görüntü işleme bilen bir arkadaştan teknik destek alınıyor. Mobil taraf bu servise yalnızca sözleşme üzerinden bağlanır.

## Şu anki durum

- [x] Proje klasörü ve belgeler
- [ ] Flutter projesi oluşturma (`app/`)
- [ ] Sprint 1: Tasarım sistemi (yukarıdaki renkler, açık/karanlık tema), Supabase projesi, giriş/kayıt, veri tabanı şeması
- Sonraki sprintler: `docs/DEVIR_NOTU.md` bölüm 9

*(Her sprint sonunda bu bölümü güncelle.)*
