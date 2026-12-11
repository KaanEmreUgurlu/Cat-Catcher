# Eşleştirme API Sözleşmesi — v0.2

*Proje sahibi: Kaan (mobil uygulama ve veri katmanı) · Model servisi: görüntü işleme alanında teknik destek veren arkadaş ([arkadaşın adı])*
*Durum: Taslak; v0.2 Claude tarafından yazıldı, teknik destek veren arkadaşın incelemesi bekleniyor*

Mobil uygulama ile model servisi arasındaki tek bağlantı noktası bu sözleşme. İki taraf da buna uyduğu sürece birbirini beklemeden çalışabilir. Uygulama önce bu sözleşmeyi taklit eden sahte bir servisle geliştirilir; gerçek model hazır olunca uygulamada yalnızca servis adresi değişir.

**Değişiklik kuralı:** Sözleşme yalnızca iki tarafın onayıyla değişir. Her değişiklikte sürüm numarası artırılır ve en alttaki değişiklik geçmişine bir satır eklenir.

---

## Akış

1. Uygulama fotoğrafın EXIF bilgisini siler ve fotoğrafı Supabase Storage'a yükler.
2. Uygulama `sightings` tablosuna bir kayıt açar (`cat_id` boş, durum `pending`).
3. Uygulama `POST /match` çağırır. Servis fotoğrafı ve konumu kendisi veri tabanından okur.
4. Servis bir karar ve aday listesi döndürür. Uygulama bu karara göre ekran gösterir.
5. Kullanıcı eşleşmeyi onaylarsa ya da yeni kedi oluşturulursa, uygulama `POST /register` çağırır. Servis o fotoğrafın parmak izini ilgili kediye kaydeder.

---

## Kimlik doğrulama

Her istekte (`/health` hariç) uygulama, kullanıcının Supabase oturum anahtarını gönderir:

```
Authorization: Bearer <kullanıcının access token'ı>
```

Servis anahtarı Supabase Auth'a doğrulatır ve görülmenin bu kullanıcıya ait olduğunu kontrol eder. Kullanıcı yalnızca kendi görülmelerini eşleştirebilir ve kaydedebilir. Servisin Supabase'e erişmek için kullandığı gizli anahtar (`sb_secret_...`) yalnızca sunucuda durur; uygulamaya hiç girmez.

---

## `POST /match`

### İstek
```json
{ "sighting_id": "uuid" }
```

| Alan | Tip | Açıklama |
|---|---|---|
| `sighting_id` | string (uuid) | `sightings` tablosundaki kayıt. Fotoğraf yolu ve tam konum bu kayıttan, veri tabanında okunur. |

v0.1'deki `image_url`, `lat` ve `lng` alanları kaldırıldı:
- **`image_url`:** İstemciden adres almak, servisi istenen her adrese istek atan bir araca çevirirdi (SSRF açığı).
- **`lat`, `lng`:** Konum zaten veri tabanında. İstemciden alınsaydı kullanıcı sahte konum gönderip başka bölgedeki kedilerle eşleştirme yapabilirdi. Konum filtresi artık tamamen veri tabanı içinde çalışıyor; tam konum servise bile dönmüyor.

### Cevap
```json
{
  "candidates": [
    { "cat_id": "uuid", "score": 0.87 },
    { "cat_id": "uuid", "score": 0.61 }
  ],
  "decision": "ask_user",
  "model_version": "dinov2-s14+yolov8n-v1"
}
```

| Alan | Tip | Açıklama |
|---|---|---|
| `candidates` | liste | En fazla 5 aday, puana göre büyükten küçüğe sıralı. `no_cat` ve `new_cat` durumlarında boş olabilir. |
| `candidates[].score` | number (0–1) | Benzerlik puanı |
| `decision` | metin | Aşağıdaki dört değerden biri |
| `model_version` | metin | Kararı veren model sürümü. Uygulama bunu `sightings` tablosuna kaydeder (tez için gerekli). |

### `decision` değerleri
| Değer | Anlamı | Uygulamanın tepkisi |
|---|---|---|
| `auto_match` | İlk aday yüksek güvenle aynı kedi | Fotoğraf doğrudan kedinin profiline eklenir; kullanıcıya "Tarçın'ı tekrar buldun!" gösterilir |
| `ask_user` | Emin değil | "Bu Tarçın mı?" ekranı; adaylar gösterilir, en sonda "Hiçbiri, yeni kedi" seçeneği bulunur |
| `new_cat` | Yakında benzer kedi yok | Yeni kedi oluşturma ve isim önerme ekranı |
| `no_cat` | Fotoğrafta kedi bulunamadı | "Kedi göremedik, tekrar dener misin?" |

Eşik değerleri servisin içindedir; uygulama yalnızca `decision` değerine bakar. Başlangıç eşikleri Ekim 2026 defter testinden (DINOv2-S, 40 kedi × 10 fotoğraf):

| En benzer kedinin puanı | Karar |
|---|---|
| > 0,792 | `auto_match` |
| 0,744 – 0,792 | `ask_user` |
| < 0,744 ya da 1,5 km içinde kayıtlı kedi yok | `new_cat` |

Bu eşikler kolay bir testten geldi ("farklı gün" testi yapılamadı); gerçek İstanbul fotoğraflarıyla yeniden ölçülecek ❓.

---

## `POST /register`

Kullanıcı bir eşleşmeyi onayladığında ya da yeni bir kedi oluşturulduğunda çağrılır.

### İstek
```json
{ "sighting_id": "uuid", "cat_id": "uuid" }
```

### Cevap
```json
{ "ok": true }
```

---

## Hatalar

| Durum | HTTP kodu | Gövde |
|---|---|---|
| Eksik ya da hatalı alan | 422 | FastAPI'nin standart doğrulama hatası |
| Oturum anahtarı yok ya da geçersiz | 401 | `{ "error": "unauthorized" }` |
| Görülme başka bir kullanıcıya ait | 403 | `{ "error": "forbidden" }` |
| Görülme, kedi ya da parmak izi bulunamadı | 404 | `{ "error": "not_found" }` |
| Fotoğraf indirilemedi | 400 | `{ "error": "image_unreachable" }` |
| Servis içi hata | 500 | `{ "error": "internal" }` |

`/register`, aynı görülme için önce `/match` çağrılmamışsa 404 döner (kaydedilecek parmak izi yok).

Uygulama 400 ve 500 hatalarında kullanıcıya "Şu an eşleştiremedik, fotoğrafın kaydedildi" der ve kaydı `pending` durumunda bırakır. Bu kayıt sonradan yeniden denenebilir.

---

## Sahte servisler

| Taraf | Ne yapar? |
|---|---|
| Flutter `MockMatchingService` | `cats` tablosundan rastgele 1–5 aday ve rastgele puan döndürür, 1 saniye bekler. Test için `forcedDecision` parametresiyle dört karar istenen zaman tetiklenebilir. |
| FastAPI sahte servisi | Aynı sözleşmeyi HTTP üzerinden taklit eder. Gerçek model ileride bu servisin fonksiyonlarının içine yerleştirilir. `/docs` adresinden test edilebilir. |

---

## Açık konular ❓
- ~~Servisin barındırılacağı yer ve kimlik doğrulama~~ → v0.2: Hugging Face Spaces, kullanıcı JWT'si
- ~~Konum filtresinin yarıçapı~~ → v0.2: 1,5 km (servis ayarı `MATCH_RADIUS_M`; tezde deneyle seçilecek)
- Fotoğraf kalitesi düşükse ayrı bir karar değeri gerekli mi?
- Yüz bulanıklaştırma servis tarafında mı yapılacak, ayrı bir adım mı olacak?

---

## Değişiklik geçmişi
| Sürüm | Tarih | Değişiklik |
|---|---|---|
| 0.1 | 21 Ekim 2026 | İlk taslak |
| 0.1 | 3 Aralık 2026 | Taraf tanımı güncellendi (proje bireysel, model tarafı teknik destek); içerik değişmedi |
| 0.2 | 11 Aralık 2026 | `/match` isteğinden `image_url`, `lat`, `lng` kaldırıldı (güvenlik); `Authorization` başlığı, 401/403/404 hataları, ilk eşikler ve 1,5 km yarıçap eklendi |
