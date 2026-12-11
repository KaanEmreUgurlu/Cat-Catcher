# Hareket dili (motion) — Aura incelemesi ve Cat Catcher'a uyarlama

*11 Aralık 2026. Kaynak: Kaan'ın iPhone ekran kaydı (82 sn, Aura – Feel Alive Again 2.8.0). Video Git dışında tutuluyor (`docs/*.mp4`).*

> **Kural:** Aura'nın ekranlarını, metinlerini, görsellerini ya da akışını kopyalamıyoruz. Yalnızca **hareket prensiplerini** (süre, eğri, sıralama) alıp kendi tasarım sistemimizle (renkler, sistem fontu, Cupertino) uyguluyoruz.

## 1. Videoda ne var?

Kayıt Aura'nın **ilk açılış (onboarding), giriş ve ödeme (paywall)** akışını gösteriyor; uygulamanın ana ekranları (görevler, profil, seviye) videoda yok. Hareket ölçümü, ardışık kareler arasındaki piksel farkıyla yapıldı (WhatsApp kaydı ~43 kare/sn).

## 2. Gözlenen hareket kalıpları

| # | Nerede (video) | Ne oluyor | Ölçülen süre |
|---|---|---|---|
| 1 | Açılış, 2,2–2,5 sn | Ortadaki logonun etrafındaki küçük kartlar **merkezden dışa doğru büyüyerek ve belirerek** yerine yerleşiyor; sonra çok yavaş, sürekli bir kayma (yüzme) devam ediyor | Yerleşme ≈ 300–350 ms; kayma sürekli |
| 2 | Sayfadan sayfaya (ör. 14,0 → 14,2 sn) | Sayfa değişimi **neredeyse anında**; büyük bir kaydırma yok. Üstteki ilerleme çubuğu sabit kalıp yalnızca dolarak ilerliyor | < 200 ms |
| 3 | Nokta ızgarası, 33–37 sn | Yüzlerce nokta **tek tek, sırayla** renkleniyor (sayaç gibi); mesaj sayıyla değil hareketle anlatılıyor | Tüm ızgara ≈ 1–1,5 sn |
| 4 | Grafik, 40,9–42,3 sn | Çizgi grafik **soldan sağa çiziliyor**, altındaki alan onunla birlikte doluyor | ≈ 1,4 sn |
| 5 | Grafik altındaki kartlar, 42–44 sn | Kartlar **birer birer** (kademeli / stagger) aşağıdan hafifçe yukarı kayıp beliriyor; sonuncusu hâlâ soluk | Kart başına ≈ 300 ms, aralarında ≈ 150 ms |
| 6 | Butona basış (16,2 sn) | Buton basılınca hafifçe **küçülüyor**, bırakınca yaylanarak geri geliyor | ≈ 100–150 ms |
| 7 | Plan değiştirme, 66,9–67,9 sn | Arka plan görseli **yumuşak geçişle (crossfade)** değişiyor; içerik yerinde kalıyor | ≈ 250 ms |
| 8 | Arka planlar | Koyu zemin üstünde **yavaş hareket eden video/görsel**, içerik önde sabit | Sürekli |

## 3. Bu hissi yaratan prensipler

1. **Kısa ve hızlı.** Geçişlerin çoğu 150–350 ms. Kullanıcı hiçbir zaman animasyonu beklemiyor. (Aura'nın sürüm notunda da "animasyonlar 2 kata kadar hızlandı" yazıyor.)
2. **Hareket bilgi taşıyor.** Noktaların dolması ve grafiğin çizilmesi süs değil; mesajın kendisi.
3. **Kademeli giriş (stagger).** Bir listenin hepsi aynı anda değil, birer birer beliriyor. Göz sırayı takip ediyor.
4. **Sabit çerçeve, değişen içerik.** İlerleme çubuğu ve alttaki buton yerinde kalıyor; yalnızca orta kısım değişiyor. Sayfalar "uçup gitmiyor".
5. **Dokunuşa anında tepki.** Basınca küçülme + bırakınca yay. Titreşimle birleşince "fiziksel" his veriyor.
6. **Arka planda yavaş, önde hızlı.** Zemin sürekli ama çok yavaş hareket ediyor; ön plandaki etkileşimler hızlı ve net.

## 4. Cat Catcher'a uyarlama

| Prensip | Bizde nerede kullanılır |
|---|---|
| Kademeli giriş | KediDex ızgarası, bir kedinin görülme geçmişi listesi, harita bölgelerinin rozetleri |
| Hareket bilgi taşır | Efsanevilik puanının dolması, "bu kediyi X kişi gördü" sayacı, eşleştirme sırasında benzerlik çubuğu |
| Merkezden dışa yerleşme | Yeni bir kedi "keşfedildiğinde" kart açılışı (kehribar vurgu + hafif titreşim) |
| Dokunuşa tepki | Tüm butonlar ve kartlar: basınca %96'ya küçülme, yaylı geri dönüş |
| Sabit çerçeve | Kayıt ve "Kedi yakala" adımları: üstte ilerleme, altta sabit buton |
| Yavaş arka plan | Açılış ekranında (isteğe bağlı) çok yavaş kayan kedi fotoğrafları |

**Erişilebilirlik:** iOS'ta "Hareketi Azalt" açıksa (`MediaQuery.disableAnimations`) kademeli girişler ve sürekli hareketler kapatılır; yalnızca kısa geçişler kalır.

## 5. Tasarım sistemi: `AppMotion`

`app/lib/core/theme/app_motion.dart` dosyasında. Süreleri ve eğrileri koda gömme; buradan oku (renklerdeki kuralın aynısı).

| Ad | Değer | Kullanım |
|---|---|---|
| `AppMotion.press` | 120 ms | Basınca küçülme |
| `AppMotion.fast` | 200 ms | Küçük durum değişimleri, crossfade |
| `AppMotion.medium` | 320 ms | Kart girişi, panel açılışı |
| `AppMotion.slow` | 600 ms | Büyük açılış (yeni kedi keşfi) |
| `AppMotion.reveal` | 1200 ms | Bilgi taşıyan hareket (puan dolması, grafik çizilmesi) |
| `AppMotion.stagger` | 60 ms | Kademeli girişte iki öğe arası |
| `AppMotion.enter` | `Curves.easeOutCubic` | Ekrana giren öğeler |
| `AppMotion.exit` | `Curves.easeInCubic` | Ekrandan çıkan öğeler |
| `AppMotion.pressedScale` | 0,96 | Basılı buton/kart ölçeği |

Not: Videodaki kart arası gecikme ≈ 150 ms idi; biz listelerimiz daha uzun olacağı için 60 ms seçtik (20 kartlık KediDex ızgarası 150 ms ile 3 saniye sürerdi).

## 6. Sıradaki adımlar
- [ ] `PrimaryButton`'a basınca küçülme (`AppMotion.pressedScale`)
- [ ] Kademeli giriş için ortak bir widget (`StaggeredEntrance`)
- [ ] "Kedi yakala" sonuç ekranında yeni kedi keşfi animasyonu (Sprint 3, eşleştirme ile)
- [ ] Ana uygulama ekranlarının (görev listesi, profil) kaydı gelirse bu belgeyi güncelle
