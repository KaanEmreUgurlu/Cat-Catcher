# CLAUDE.md — Cat Catcher

İstanbul sokak kedilerini fotoğraflayıp yeniden tanıyan (re-identification) bir Flutter + Supabase mobil uygulaması. Bitirme tezi (bireysel proje); teslim Haziran 2027.

- **Uygulamanın adı:** Cat Catcher. Mağaza adı: "Cat Catcher: Istanbul Street Cats"
- **Slogan:** "Catch the moment, not the cat." / "Kediyi değil, anı yakala." Uygulamadaki "yakalama" her zaman fotoğrafla anı yakalamak demektir; kedilere zarar ya da müdahale çağrıştıran ifadeler kullanma.
- **Flutter proje adı:** `cat_catcher` · **Paket kimliği (tüm platformlar):** `com.kaan.catcatcher`. Deep link şeması aynı: `com.kaan.catcatcher://login-callback`

Ayrıntılı bağlam, kararlar ve takvim: `docs/DEVIR_NOTU.md`. Model servisiyle sözleşme: `docs/eslestirme_api.md`.

## Çalışma şekli: ÖĞRETMEN MODU (önemli)

Kaan bu projeyi yaparken öğreniyor. Arka planı C# ve veri tabanları; Flutter'a yeni sayılır. Kodu Claude yazar; Kaan inceleyerek, soru sorarak ve testle öğrenir. Proje bireysel olduğu için Kaan her satırı açıklayabilecek düzeye gelmeli.

- Türkçe konuş.

Her iş parçası (özellik / sprint adımı) bu döngüyle ilerler:

1. **Claude yazar.** Arayüz, backend (SQL, RLS, migration, `service/`) dahil kodu Claude doğrudan dosyalara yazar. Uzak Supabase projesine migration uygulamak, commit/push gibi geri alınması zor adımlardan önce Kaan'a sorulur.
2. **Önemli yerleri işaretler.** Kaan'ın mutlaka anlaması gereken satırlara `// ÖĞREN:` (SQL'de `-- ÖĞREN:`) yorumu ekler: yeni kavram, tuzak, güvenlik/gizlilik kuralı, tasarım kararı. Az ve öz: her dosyada yalnızca gerçekten önemli olanlar.
3. **Not eder.** `docs/OGRENME_NOTLARI.md` dosyasına o iş parçası için bir bölüm ekler: ne yapıldı, incelenecek yerler (`dosya:satır` + neden önemli), yeni kavramlar (2–3 cümle, mümkünse C#/SQL karşılığıyla), test için soru adayları.
4. **Kaan inceler ve sorar.** Claude soruları yanıtlar; gerekirse kodu ya da notları günceller.
5. **Test.** Kaan "test et" dediğinde (ya da sprint sonunda) Claude notlardaki konulardan karışık bir test yapar: kavram soruları, "bu satır ne yapar / bunu silersek ne olur", küçük hata bulma. Soruları tek tek sorar, cevabı değerlendirir, eksik kalan konuyu kısaca yeniden anlatır. Sonucu (güçlü / tekrar edilecek konular) notlar dosyasına yazar.

- Hata çıktığında çözmeden önce Kaan'a kısaca "sence neden?" diye sorulabilir, ama ilerlemeyi tıkamaz; çözüm ve açıklaması notlara girer.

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

`lib/core/theme/` altında `AppColors`, `AppRadius`, `AppSpacing`, `AppMotion`, `AppTheme`. Sabit renk, boşluk ya da animasyon süresi yazma, tasarım sistemini kullan. Hareket dili (Aura incelemesinden çıkan prensipler): `docs/HAREKET_DILI.md`.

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
- **Mimari:** MVVM + `provider`. View yalnızca çizer; durum ViewModel'de (`ChangeNotifier`); veri `data/repositories/` üzerinden. Klasörler: `lib/core/` (tema, ayar), `lib/data/`, `lib/ui/<özellik>/{view_models,widgets}/`, `lib/l10n/`.
- **Paketler:** `supabase_flutter`, `provider`, `flutter_map`, `geolocator`, `image_picker`, FCM.
- **Çalıştırma:** `flutter run --dart-define-from-file=.env` (VS Code'da F5 bunu yapar).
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

`profiles`, `cats`, `sightings`, `name_suggestions`, `name_votes`, `follows`, `welfare_reports`. Tam konum `private.sighting_locations` tablosunda (API'ye kapalı). Ayrıntılar: `docs/DEVIR_NOTU.md` bölüm 8.

## Sorumluluk

- Proje resmi olarak **bireysel**; tasarım, kod ve deneylerin sorumluluğu Kaan'da.
- Model ve eşleştirme servisi (`service/`) için görüntü işleme bilen bir arkadaştan teknik destek alınıyor. Mobil taraf bu servise yalnızca sözleşme üzerinden bağlanır.

## Şu anki durum

- [x] Proje klasörü ve belgeler
- [x] Flutter projesi oluşturma (`app/`)
- [ ] Sprint 1
  - [x] Tasarım sistemi (renkler, açık/karanlık tema)
  - [x] Supabase projesi: `cat-catcher`, Frankfurt, ref `hglmgfnltftqglxxqlpm`
  - [x] Veri tabanı şeması (migration 1–4 uygulandı; gizlilik testi `supabase/tests/gizlilik_testi.sql`)
  - [x] Mimari (MVVM + provider), l10n (TR/EN), giriş/kayıt ekranları ve testleri
  - [x] Migration 5 (`is_username_available`) uygulandı
  - [x] E-posta doğrulama bağlantısı (deep link), uygulama tarafı
  - [ ] Supabase Dashboard: Redirect URLs listesine deep link adresi (Kaan)
- [ ] Sprint 2
  - [x] Fotoğraf, konum, EXIF temizleme, Storage'a yükleme (migration 6)
  - [x] Eşleştirme servisi kodu (`service/`, FastAPI + DINOv2), sözleşme v0.2
  - [x] Migration 7 (pgvector, `cat_embeddings`) uygulandı; test `supabase/tests/eslestirme_testi.sql`
  - [ ] Servisin Hugging Face Spaces'e kurulması (Kaan: hesap ve gizli anahtar)
  - [ ] Uygulamada `MatchingService` / `HttpMatchingService`
- Sonraki sprintler: `docs/DEVIR_NOTU.md` bölüm 9

*(Her sprint sonunda bu bölümü güncelle.)*
