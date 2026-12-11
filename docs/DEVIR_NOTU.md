# Cat Catcher — Devir Notu

*Son güncelleme: 3 Aralık 2026 · Bitirme tezi (bireysel) · Teslim: Haziran 2027*

Bu belge, projenin bütün kararlarını, gerekçelerini, araştırma bulgularını ve sıradaki adımları tek yerde toplar. Repoda `docs/` altında durur; Claude Projects'e de kopyası yüklenir.

İşaretler: ✅ **Karar** (kesinleşti) · 💡 **Öneri** (konuşuldu, henüz kesinleşmedi) · ❓ **Açık soru**

---

## 1. Proje tek paragrafta

İstanbul'daki sokak kedilerini fotoğraflayıp paylaşmaya ve keşfetmeye teşvik eden bir mobil uygulama. Kullanıcı bir kedinin fotoğrafını çeker; yapay zekâ bu kedinin daha önce görülüp görülmediğini anlar (bireysel yeniden tanıma / *re-identification*). Kedi daha önce görülmüşse fotoğraf onun profiline eklenir, görülmemişse kullanıcı yeni bir kedi "keşfetmiş" olur ve isim önerebilir. Her kedinin kaç farklı kişi tarafından, ne kadar süredir görüldüğüne göre bir **efsanevilik** puanı vardır. Yanında mahalle kedilerini takip etme ve refah bildirimleri ("yaralı", "mama kabı boş") yer alır.

- ✅ Platform: Flutter mobil uygulama + Supabase, **iOS öncelikli** (Android de desteklenir)
- ✅ Kapsam: Şimdilik **yalnızca İstanbul**
- ✅ Sıralama: Önce mobil uygulama, sahte (mock) eşleştirme servisiyle; model sonra takılacak
- ✅ Aralık 2026: Diğer kişisel projeler donduruldu, odak tamamen bu projede
- ✅ Uygulamanın adı: **Cat Catcher** (bölüm 4)

---

## 2. Neden bu proje seçildi?

Ekim 2026'da yaklaşık 30 fikir pazar araştırmasıyla karşılaştırıldı. Ölçütler: gerçek bir boşluk, Türkiye'ye özgülük, tez için teknik derinlik ve Haziran 2027'ye yetişme.

**Kedi projesinin lehine olanlar:**
- **Talep kanıtlanmış, ama kimse kedinin kimliğini sahiplenmemiş.** 2026 yazında "gerçek kedi toplama" uygulamaları dalga yaptı (bölüm 3). Bunlar kediyi cins ve görünüş üzerinden değerlendiriyor; farklı kullanıcıların aynı kediyi gördüğünü bilen ortak bir kimlik sunmuyor.
- **İstanbul'a çok özgü.** Şehirde 200 binden fazla kedi yaşadığı tahmin ediliyor ve kediler turizm tanıtımının parçası. Tombili ve Gli gibi şimdiden "efsane" olmuş kediler var.
- **Akademik çekirdek kanıtlanmış.** Hello Street Cat çalışmasında 69 kedinin 2.796 fotoğrafıyla eğitilen Siamese ağlar %97'ye varan doğruluk vermiş.
- **Kaan'ın ilgi alanlarını birleştiriyor:** oyunlaştırma, fotoğraf ve yapay zekâ.

**Diğer adaylar (ileride lazım olursa):**
- **Sanayi puanlama (2. sıra):** Gerçek boşluk ve net gelir modeli var; ama iki taraflı platform olduğu için ustaları sisteme katmak yavaş.
- **Yaşlı bakım koordinasyonu:** Yurt dışında örnekleri var, Türkiye'de yerel bir uygulama bulunamadı.
- **Beli modeli:** Arkadaş tabanlı, karşılaştırmalı restoran sıralaması. Yurt dışında çok popüler, Türkiye'de benzeri görülmedi.
- **Elenenler:** Fal pazaryeri (hukuki risk), radyoloji AI (mevzuat), kültür günlüğü ve günlük fotoğraf (kalabalık alan).

---

## 3. Rakip analizi (Ekim–Kasım 2026)

| Uygulama | Ne yapıyor? | Durum |
|---|---|---|
| **CatchCat** | Gerçek kedileri AR ile "yakalayan" oyun. YOLO ve SSD ile cins tespiti; 3D model, savaş istatistikleri, nadirlik seviyesi, kart. Fotoğraflar telefonda işleniyor. Oyuncular arası savaş modu ve kayıp hayvan özelliği planlanıyor. | Haziran 2026, Android. Viral oldu; ilk gün 2.000 kullanıcı, sunucular çöktü, ~48 saat Google Play'den çekildi. iOS geliştiriliyor. Geliştirici: Sebastian Seidel. |
| **Catch Cat - Catemon** | Kedi fotoğraflarını çıkartma albümüne çeviren koleksiyon; kişisel, arkadaş ve dünya haritası. | Temmuz 2026, iOS. 10 binden fazla indirme, çok az puan. Geliştirici: Ramazan Tugay Kahraman. |
| **Cat Me If u Can** | Ortak dünyada sokak kedisi toplama; aynı kediyi birden fazla oyuncu "yakalayabiliyor". | iOS. |
| **Whisker Tracker** | Kedi bakıcıları için topluluk uygulaması. Kedi yüzü tanıma, benzer profilleri bağlama ("Cat Entity Linking") ve yanlış bağlantıyı ayırma, sağlık durumu, gizli konum. | 2024'ten beri, iOS, ABD odaklı. Sadece 15 puan; büyüyememiş. **İşlev olarak en yakın rakip.** |
| **CatChat** | Bir sokak kedisine başka birinin zaten bakıp bakmadığını kontrol etme. | Eylül 2026, Bükreş'te bir gönüllü derneği. |
| **Catlas** | "Pokémon GO ama kediler için", NFT'li. | Hackathon projesi. |

**Bizim farkımız:**
- **Ortak kedi kimliği:** Görücü sayısı, zaman çizelgesi, efsanevilik. CatchCat'te nadirlik renk ve boya dayanıyor; bizimki görücü sayısına ve sürekliliğe dayanmalı.
- **İstanbul odağı ve hikâyesi:** Türkçe ve İngilizce.
- **Bakım katmanı:** Takip ve refah bildirimleri.
- **Oyunlaştırma bir tatlandırıcı, ana ürün değil.** CatchCat'le "daha iyi bir kedi oyunu" olarak yarışılmaz.

**Rakiplerden alınan dersler:**
- CatchCat'in sunucu çöküşü → viral olma ihtimaline karşı altyapıyı baştan düşün.
- Whisker Tracker'ın "yanlış bağlantıyı ayır" özelliği → bizim "bu farklı kedi" düzeltme akışımız doğru bir fikir.
- CatchCat'in fotoğrafı telefonda işlemesi → bizim model sunucuda çalışacak, gizlilik politikası açıkça yazılmalı.
- CatChat → refah katmanı ilk sürümde olmalı.

💡 Üç rakibi kendin dene (yarım saat yeter): neyi sevdin, nerede sıkıldın, ne eksik? Notlar hem ürüne hem tezin rakip analizine gider.

---

## 4. Uygulamanın adı ✅

**Karar (3 Aralık 2026): Cat Catcher**
- **Mağaza adı:** "Cat Catcher: Istanbul Street Cats". İstanbul vurgusu, alandaki diğer "catch"li uygulamalardan ilk bakışta ayırır.
- **Slogan:** "Catch the moment, not the cat." / "Kediyi değil, anı yakala." "Yakalama" fotoğrafla anı yakalamak demek; bu, "yakalayıcı" çağrışımının kedi besleyen gönüllüleri itme riskini tersine çevirir.
- **Flutter proje adı:** `cat_catcher`, paket kimliği öneki `com.kaan`.
- **Bilinen riskler:** Tam bu adla uygulama bulunmadı (yüzeysel arama), ama yakın isimler var: CatchCat, Catch Cat - Catemon, CatsCatch, Kitty Catcher, Catch the Cat. Görsel kimlik CatchCat'in oyun estetiğinden (kart, savaş, 3D) belirgin şekilde uzak tutulmalı.

**Elenen adaylar ve nedenleri:**
- **Catemon / Catemon Go:** Mevcut bir uygulamanın adı ve ara rapordaki rakip tablosunda yer alıyor. App Store aynı adı kabul etmez; "Go" eki ise Pokémon GO çağrışımı ekliyor.
- **PissyPissy:** İngilizcede "pissy" huysuz demek; *piss* çiş anlamında.
- **What the Cat:** Eğlenceli ve İngilizce, ama kelime oyunu bir küfre dayanıyor; jüri ve kurum iş birliklerinde laubali durabilir.

**Değerlendirilen diğer adaylar:**
- **PisiPisi:** Türklerin kedi çağırma şekli, sıcak ve İstanbul'a özgü. Uygulama olarak boş görünüyor. Ancak Türkiye'de **"pisipisi" adında bir kedi kumu markası** var; ayrıca yabancılar "Pisi"yi "pissy" diye okuyabilir.
- **Purrspot**, **Alleycat**, **Meowstanbul:** "catch" kelimesinden uzak İngilizce seçenekler (doğrulanmadı).
- İngilizce konuşanların kedi çağırma şekli olan "pspsps" de dolu: aynı adda bir uygulama ve bir oyun var.

**Yayından önce yapılacak kontroller (Cat Catcher için):**
- [ ] App Store ve Google Play'de tam isim araması
- [ ] Türk Patent marka araştırması (yazılım için sınıf 9 ve 42)
- [ ] Yurt dışı için WIPO Global Brand Database
- [ ] Alan adı (örneğin `catcatcher.app`) ve Instagram kullanıcı adı

---

## 5. Marka ve tasarım ✅

### Renk paleti
Hikâyesi: **çınar yeşili, kedi gözü kehribarı, taş kreması, kiremit çatı.**

| Renk | Kod | Görev | Not |
|---|---|---|---|
| Orman yeşili | `#234F1E` | Ana marka rengi, butonlar, logo | Beyazda 9,5:1 |
| Yosun yeşili | `#466D1D` | Basılı buton hâli, illüstrasyon | Ana yeşile çok yakın; ayrı rol verme |
| Mor-gri | `#7C6E7F` | İkon, dekor | Krem zeminde küçük metin için koyulaştır (`#6B5E6E`) |
| Lavanta-gri | `#ADADC9` | Kenarlık, pasif öğe | Beyazda 2,2:1; **metin için kullanılmaz** |
| Kehribar | `#E9A23B` | Rozet, efsane, ödül | Yeşil ve kehribar en klasik iki kedi gözü rengi |
| Taş kreması | `#F6F1E7` | Arka plan | |
| Mürekkep | `#1C211B` | Ana metin | |
| Kiremit | `#C4513A` | Uyarı: yaralı, acil | |

Karanlık mod karşılıkları `CLAUDE.md` dosyasındaki tabloda.

### Arayüz kararları
- **iOS öncelikli premium his:** Hedef kitlenin çoğu iOS kullanıcısı; uygulama iOS'ta Android gibi görünmemeli. Cupertino bileşenleri, buzlu cam yüzeyler (`BackdropFilter`), sistem fontu (SF Pro), büyük başlıklar, yumuşak gölgeler, titreşim geri bildirimi.
- **Karanlık mod zorunlu.**
- **Haritada kediler bölge olarak:** Sayı rozetli yumuşak daireler. Kehribar rozet = bölgede efsane kedi, kiremit nokta = yardım bekleyen kedi.
- Okunabilirlik: bütün metinler en az 4,5:1 kontrast.

### Referans ekran
**Keşfet (harita) ekranı**, açık ve karanlık mod: [Kedi Haritası Ekranı tasarım tuvali](https://claude.ai/artifact/ExJb7AsXLzztUhmZQADAb2)
- Üstte yüzen başlık kartı (semt adı, yakındaki kedi sayısı, arama, bildirim zili)
- Filtre çipleri: Tümü, Efsaneler, Takip ettiklerim, Yardım bekleyen
- Bölge tabanlı harita ve konum butonları
- Alt panel: "Yakındaki kediler" kartları (seviye rozeti, kaç kişi gördü)
- Tab bar: Keşfet, KediDex, ortada büyük kamera butonu, Takip, Profil

💡 Sıradaki tasarımlar: kedi profili ve "Bu Tarçın mı?" eşleştirme ekranı.

### İleride
- Logo: en fazla iki renk (orman yeşili + kehribar) ve tek renkli bir sürüm.
- Efsanevilik seviyeleri için ayrı bir renk skalası (Sıradan → Mitik).

---

## 6. Ürün

### Temel döngü
**Gör → Çek → Yapay zekâ eşleştirir → Kedi profili güncellenir → Keşfet**

### MVP özellikleri 💡
- Kamera ile kedi tespiti ve otomatik kırpma
- Yeniden tanıma: "Bu Tarçın mı?" akışı (otomatik eşleşme / kullanıcıya sor / yeni kedi)
- Kedi profili: fotoğraf galerisi, görülme zaman çizelgesi, topluluğun koyduğu isim
- Bölge bazlı harita (nokta değil)
- Efsanevilik puanı ve seviyeleri
- Kişisel koleksiyon (KediDex), beğeni, yorum
- **Kedi takibi ve refah bildirimleri.** Kalıcılığı oyun katmanı değil bu katman sağlar. Örnek: "Takip ettiğin kedi 3 gündür görülmedi."
- **Kayıp kedi bulma.** Aynı modeli tersine kullanır: ev kedisi kaybolan kişi fotoğraf yükler, sokakta çekilen fotoğraflarla eşleştirilir.

### Sonraki sürümler 💡
- Kısırlaştırma ve aşı takibi (gönüllüler ve belediyeler için panel)
- Besleme nöbeti ve mama noktaları haritası
- Semt liderlik tabloları, sezonluk etkinlikler, haftalık tema fotoğraf yarışması
- Turistler için "efsane kediler rotası"
- Yıl sonu "Kedi Wrapped"

### Efsanevilik puanı 💡
| Bileşen | Açıklama |
|---|---|
| Görücü sayısı | Kaç **farklı** kişi gördü. Logaritmik sayılır; tek kişinin 50 fotoğrafı puanı şişirmez. |
| Süreklilik | İlk ve son görülme arasındaki süre |
| Nadirlik | Tüy deseninin o bölgede ne kadar seyrek olduğu |
| Topluluk sevgisi | Beğeniler ve isim önerileri |

Seviyeler: **Sıradan → Bilinen → Ünlü → Efsane → Mitik.** Targız'daki puan ve seri motoru buraya uyarlanabilir.

### Gelir fikirleri (ileride) 💡
Sponsorlu mama noktaları, kafeler için "kedi dostu mekân" rozeti, belediyeler için popülasyon paneli, efsane kedilerin kart, takvim ve çıkartmaları (gelirin bir kısmı barınaklara).

### Kapsam dışı ✅
Sokak köpekleri. Türkiye'de şu an hukuki ve siyasi açıdan çok hassas bir konu.

---

## 7. Riskler ve önlemler

| Risk | Önlem |
|---|---|
| Kedilere zarar verilmesi | Tam konum asla gösterilmez, sadece kaba bölge. Yavru ve hasta kedilerin konumu tamamen gizlenir. |
| Fotoğraftaki gizli GPS bilgisi | Fotoğraf yüklenmeden önce **EXIF bilgisi silinir**. |
| Fotoğraflardaki insan yüzleri (KVKK) | Otomatik yüz bulanıklaştırma (model tarafı). |
| Yanlış eşleşme | Topluluk "bu farklı kedi" diye düzeltebilir. |
| Soğuk başlangıç (boş görünen uygulama) | Önce tek bir semtte yoğunlaş. Kapalı beta önce kampüste, sonra pilot semtte. |
| Yenilik etkisinin sönmesi | Takip ve refah katmanı MVP'de olmalı. Gönüllü besleyiciler en sadık kitle. |
| Viral anlık yük (CatchCat örneği) | Supabase ve servis tarafında ölçeklenme baştan düşünülmeli. |

**Talebi ucuzca test etme fikirleri 💡** (sonuçları tezde "kullanıcı ihtiyaç analizi" olarak kullanılabilir)
- "Moda'nın Kedileri" gibi bir Instagram/TikTok hesabı aç; her kediye isim ver ve 3–4 hafta etkileşimi izle.
- Mama veren 5–10 gönüllüyle görüş.
- Basit bir tanıtım sayfası ve bekleme listesi aç.

---

## 8. Teknik mimari 💡

- **Klasör yapısı (monorepo):** `app/` (Flutter), `service/` (FastAPI), `supabase/` (migration'lar), `docs/`
- **Flutter:** iOS'ta Cupertino bileşenleri; tasarım sistemi `AppColors`, `AppRadius`, `AppSpacing`, `AppTheme` (bölüm 5'teki palet, açık ve karanlık tema). Durum yönetimi: MVVM + provider ✅ (11 Aralık 2026)
- **Supabase:** Auth, Postgres + **PostGIS** (konum), Storage (fotoğraflar), ileride **pgvector** (parmak izleri)
- **Paketler:** `flutter_map` (OpenStreetMap; API anahtarı ve faturalandırma gerektirmiyor), `geolocator`, `image_picker`, FCM (bildirimler)
- **Eşleştirme:** Uygulama soyut bir `MatchingService` arayüzüyle konuşur. Arkasında önce `MockMatchingService`, sonra `HttpMatchingService` olur; değişiklik tek satır.
- **Dil:** Türkçe ve İngilizce, baştan l10n ile

### Ana tablolar
| Tablo | İçerik |
|---|---|
| `profiles` | Kullanıcılar |
| `cats` | Kedi, isim, efsanevilik puanı, ilk ve son görülme |
| `sightings` | Her fotoğraf: tam konum (gizli), kaba bölge, tarih, kedi, eşleşme durumu, model sürümü |
| `name_suggestions` | İsim önerileri ve oylar |
| `follows` | Takip edilen kediler |
| `welfare_reports` | Refah bildirimleri |
| *(ileride)* parmak izi sütunu | pgvector |

### Gizlilik kuralları ✅
1. Tam koordinat yalnızca veri tabanında kalır. Uygulama, kaba bölgeyi gösteren bir görünümden okur. Bu kural Supabase RLS ile sağlanır.
2. Fotoğraflar yüklenmeden önce EXIF bilgisi temizlenir.

---

## 9. Takvim

Ara raporda (Tablo 7) danışmana bu takvim sunuldu; buna uymak önemli.

| Dönem | Hedef | Durum |
|---|---|---|
| 1. Dönem, Aşama 1 | Fikir seçimi, pazar araştırması, ön deney, mimari, API sözleşmesi, marka ve arayüz taslağı | ✅ Tamamlandı |
| 1. Dönem, Aşama 2 | Sprint 1–3: veri tabanı şeması ve RLS, kamera/konum/yükleme, sahte eşleştirme servisi ve eşleştirme ekranı → eşleştirme akışı çalışan ilk prototip | ⏳ Başlıyor |
| 1. Dönem sonu (Aralık–Ocak) | Sprint 4–6: kedi profilleri, harita, takip, bildirimler; kendi veri setinin toplanması ve model deneyleri → uçtan uca prototip | |
| 2. Dönem (Şubat–Mart) | Gerçek modelin entegrasyonu; kampüste ve pilot semtte kapalı beta | |
| 2. Dönem (Nisan–Haziran) | Açık lansman, kullanıcı çalışması, deneylerin tamamlanması, tez yazımı | |

### Mobil uygulama sprintleri 💡
| Sprint | İş | Yeni öğrenilecek |
|---|---|---|
| 1 | Flutter projesi, tasarım sistemi (palet, açık/karanlık tema, Cupertino temeli), Supabase projesi, giriş/kayıt, veri tabanı şeması | Migration, RLS, ThemeData |
| 2 | Kamera, konum, EXIF temizleme, fotoğraf yükleme, görülme kaydı | Storage, PostGIS |
| 3 | `MockMatchingService`, "Bu Tarçın mı?" ekranı, yeni kedi ve isim önerme | Servis katmanı, arayüz tasarımı |
| 4 | Keşfet ekranı (referans tasarım), kedi profili, galeri, zaman çizelgesi | `flutter_map`, `BackdropFilter`, konum sorguları |
| 5 | KediDex, takip, bildirimler, efsanevilik puanı | FCM, veri tabanı fonksiyonları |
| 6 | Refah bildirimleri, TR/EN, cilalama, beta hazırlığı | l10n |

- 💡 Pilot semt önerisi: **Kadıköy–Moda** (alternatifler: Cihangir, Balat). ❓ Kesinleşmedi.

---

## 10. Model testi bulguları (20 Ekim 2026)

### Kurulum
- **Defter:** `kedi_tanima_testi.ipynb` (Google Colab, T4 GPU)
- **Veri:** Kaggle *Cat Individuals* (518 kedi, 13.536 fotoğraf). Rastgele 40 kedi × 10 fotoğraf = 400 fotoğraf. Büyük ihtimalle ev kedileri; fotoğraflarda çekim tarihi yok.
- **Akış:** YOLOv8n ile kedi tespiti (kutuya %10 pay) → parmak izi (embedding) → kosinüs benzerliği → her fotoğraf sırayla sorgu yapılır
- **Modeller:** MegaDescriptor-T-224 (hayvan yeniden tanıma için temel model) ve DINOv2-S (genel görüntü modeli). İnce ayar yapılmadı.

### Sonuçlar
| Ölçüt | MegaDescriptor-T | DINOv2-S |
|---|---|---|
| Sorgu sayısı | 400 | 400 |
| Rank-1 | %94,2 | **%98,5** |
| Rank-5 | %97,8 | **%99,5** |
| mAP | %77,6 | **%92,5** |

### Görsel incelemeden çıkanlar
1. **Test fazla kolay.** Aynı kedinin fotoğrafları çoğunlukla art arda çekilmiş, neredeyse aynı kareler (benzerlik 0,9 üstü).
2. **Model sahneye fazla bakıyor.** Kucakta tutulan siyah bir kedi sorgulandığında, 2. sırada tamamen farklı görünen tekir bir yavru çıktı (0,49), çünkü o da kucakta tutuluyordu. Aynı siyah kedinin farklı ortamlardaki fotoğrafları daha düşük puan aldı (0,46–0,47).
3. **Olumlu işaret:** Aynı pembe kafeste çekilmiş iki farklı kedi birbirine karıştırılmadı.
4. **Kırpma yetersiz:** Kutunun içinde insan kolu, kıyafet ve arka plan kalıyor.
5. **Genel model özel modeli geçti.** Olası nedenler: MegaDescriptor'ın en küçük sürümü denendi; model ağırlıklı olarak yaban hayvanlarıyla eğitildi; DINOv2 neredeyse aynı karelerde çok güçlü.

### Tez için anlamı
- Hazır modeller temel olarak çalışıyor; sıfırdan model eğitmek gerekmiyor.
- **Araştırma sorusu (ara raporda sunuldu):** *"Sokak kedilerinin yeniden tanınmasında arka plan ve ortam değişikliğinin etkisi ile konum filtresinin ve arka plan silmenin (segmentasyon) doğruluğa katkısı."*
- Gerçek test, **kendi çekilecek, farklı günlere yayılmış sokak kedisi fotoğraflarıyla** yapılacak.

### Bekleyen deneyler
- [ ] DINOv2'nin görsel kontrol ızgarası
- [ ] Kırpma payını sıfırla (`pay=0.0`)
- [ ] 200 kedi ile test (zorlaştırma)
- [ ] MegaDescriptor-L-384 ile test
- [ ] Segmentasyonla arka planı silme
- [ ] İnce ayar ve başka bir şehirde/semtte daha önce görülmemiş kedilerle test
- [ ] Görüntü + konum filtresi karşılaştırması

### Öğrenilen ders: Colab çökmesi
Çekirdek RAM dolduğu için çöktü; ardından gelen `NameError: glob` hatası bunun sonucuydu. Çözüm: fotoğrafları okurken `img.thumbnail((800, 800))` ile küçültmek. Çökme sonrası hafıza silinir, defter **baştan** çalıştırılmalı.

---

## 11. Fotoğraf toplama planı

**Kurallar:**
- 10–15 kedi seç; her birini **en az 3 farklı günde**, mümkünse farklı yerlerde çek.
- Farklı açılar ve ışık koşulları: yandan, önden, otururken, yürürken.
- Her kediye bir klasör aç; klasörün adı kedinin adı olsun.
- Fotoğrafları **WhatsApp ile aktarma**, çünkü çekim tarihi bilgisi silinir.
- Veri hazır olunca defterde `KAYNAK = "zip"` yapılarak gerçek "farklı gün" testi yapılır.

**❓ Nerede toplanacak?** Ara raporda "Kütahya'da toplanan verilerle ince ayar, İstanbul'da daha önce görülmemiş kedilerle test" yazdı. Çoğunlukla İstanbul'daysan aynı fikir iki farklı İstanbul semtiyle de yapılabilir: bir semtte eğit, pilot semtte test et. Tezde bu da güçlü bir genelleme sonucu olur. Değişiklik olursa tez raporunda gerekçesiyle belirt.

**Hızlandırma:** Her çekimde aynı yerde art arda 2–3 gün çek; semtte yaşayan 2–3 kişiyi gönüllü veri toplayıcı yap.

---

## 12. Sorumluluk ve akademik durum ✅

| Konu | Durum |
|---|---|
| Proje türü | **Bireysel.** Tasarım, kod ve deneylerin sorumluluğu Kaan'da. |
| Model tarafı | Görüntü işleme bilen bir arkadaştan teknik destek. Mobil uygulama servise yalnızca sözleşme üzerinden bağlanır (`docs/eslestirme_api.md`). |
| Danışman | Doç. Dr. Durmuş Özdemir |
| Ara rapor | 20 Kasım 2026'da teslim edildi (10 sayfa, 5 soru yapısında). |
| Yapay zekâ kullanımı | Ara raporda açıkça belirtildi: Claude Code kod yazdırmak için değil, kavram açıklama ve kod inceleme için kullanılıyor (`CLAUDE.md` öğretmen modu). |

**Dikkat:** Arkadaşın model kodunun büyük kısmını yazacaksa bunu danışmanla önceden konuş. Ara raporda yazılanla tezde yazılan tutarlı olmalı.

---

## 13. Öğrenme yol haritası

**Hedef:** Tezin büyük kısmını Kaan kendi yapacak ve öğrenecek ("balık tutmayı öğren").

| Faz | Süre | Konu | Kaynak |
|---|---|---|---|
| 1 | 1–2 hafta | Python, NumPy, Pandas | Kaggle Learn: Python, Pandas |
| 2 | 2–3 hafta | Derin öğrenme sezgisi | 3Blue1Brown sinir ağları serisi; fast.ai *Practical Deep Learning for Coders* ilk 3 ders |
| 3 | 2–3 hafta | PyTorch | PyTorch "Learn the Basics"; learnpytorch.io |
| 4 | 2–3 hafta | Yeniden tanıma: metric learning, triplet loss, fine-tuning | WildlifeDatasets/MegaDescriptor ve Hello Street Cat makaleleri |
| 5 | 1–2 hafta | Servis: FastAPI, pgvector | FastAPI resmi eğitimi; Supabase pgvector dokümanları |

Şu an öncelik mobil taraf; Faz 2–4 model çalışmaları başlayınca öne alınır.

**Yöntem:**
- Bilerek bir şeyleri değiştir; her değişiklik bir mini deneydir.
- Claude'dan "yaz" yerine "açıkla" ya da "ipucu ver" iste. Önce kendin yaz, sonra incelet.
- **Öğrenme günlüğü:** Her gün 3–4 satır. Tezin yöntem bölümünün ham maddesi olur.
- Multi-agent sistemi kod yazdırmak için değil, test ve mağaza yayını için kullan.

---

## 14. Açık sorular ❓

- [ ] Cat Catcher için Türk Patent, alan adı ve Instagram kontrolleri (bölüm 4)
- [ ] Pilot semt (öneri: Kadıköy–Moda)
- [ ] Fotoğraf toplama yeri: Kütahya mı, İstanbul'da iki farklı semt mi? (bölüm 11)
- [ ] İstanbul'da kalınacak dönem (kapalı beta buna göre planlanacak)
- [x] Durum yönetimi kütüphanesi: MVVM + provider (11 Aralık 2026)
- [ ] Model seçimi: DINOv2 mi, MegaDescriptor mı? Kendi verisiyle yapılacak teste göre karar verilecek.
- [ ] Kayıp kedi bulma MVP'ye girecek mi?
- [ ] FastAPI servisinin nerede barındırılacağı ve kimlik doğrulama
- [ ] Kaggle *Cat Individuals* veri setinin lisansı (ara raporda Şekil 3'te kullanıldı)
- [ ] Hello Street Cat makalesinin yazar adları (ara rapor kaynakçasında eksik)

---

## 15. Sıradaki adımlar

1. Bu üç belgeyi proje klasörüne koy: `CLAUDE.md` köke, diğer ikisi `docs/` klasörüne. Eski sürümleri sil.
2. `flutter create --org com.kaan --project-name cat_catcher app` ile Flutter projesini oluştur. Paket kimliği mağazaya çıktıktan sonra değiştirilemez.
3. Claude Code'u kök klasörde yeniden başlat ve "Bu projede nasıl çalışacağız?" diye sorarak öğretmen modunu test et.
4. Sprint 1: Tasarım sistemi (palet, açık/karanlık tema) → Supabase projesi → veri tabanı şeması → giriş/kayıt.
5. Fotoğraf toplamaya başla (bölüm 11).
6. Rakip uygulamaları dene ve notlarını al (bölüm 3).

---

## Kaynaklar

- Rakipler: [CatchCat (BritBrief)](https://britbrief.co.uk/tech/apps/catchcat-returns-to-play-store-after-viral-surge.html) · [CatchCat (dev.ua)](https://dev.ua/en/news/catchcat-1782109586) · [Catch Cat - Catemon](https://mwm.ai/apps/catch-cat-catemon/6783005025) · [Cat Me If u Can](https://mwm.ai/apps/cat-me-if-u-can/6782892148) · [Whisker Tracker](https://apps.apple.com/us/app/id6651852332) · [CatChat (Romania Insider)](https://www.romania-insider.com/bucharest-association-launches-app-people-caring-stray-cats) · [Catlas](https://hackquest.io/projects/Catlas)
- İsim: [pisipisi kedi kumu (epey)](https://www.epey.com/kedi-kumu/pisipisi-ince-taneli-sabun-kokulu-10-kg.html) · [Pspsps - Cat Translator](https://apps.apple.com/us/app/-/id6754101108)
- [İstanbul kedileri ve turizm (Halk TV)](https://halktv.com.tr/ekonomi/turkiyenin-kedi-aski-dunya-gundeminde-yeni-turizm-elcisi-olarak-kabul-ediliyor-846404h)
- Akademik: [Siamese Networks for Cat Re-Identification (Hello Street Cat)](https://arxiv.org/abs/2501.02112) · [WildlifeDatasets / MegaDescriptor](https://arxiv.org/abs/2311.09118) · [DINOv2](https://arxiv.org/abs/2304.07193) · [MegaDescriptor modelleri (Hugging Face)](https://huggingface.co/collections/BVRA/megadescriptor)
- Veri: [Kaggle: Cat Individuals](https://www.kaggle.com/datasets/timost1234/cat-individuals)
