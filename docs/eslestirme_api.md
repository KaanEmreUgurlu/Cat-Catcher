# Eşleştirme API Sözleşmesi — v0.1

*Proje sahibi: Kaan (mobil uygulama ve veri katmanı) · Model servisi: görüntü işleme alanında teknik destek veren arkadaş ([arkadaşın adı])*
*Durum: Taslak; iki tarafın onayı bekleniyor*

Mobil uygulama ile model servisi arasındaki tek bağlantı noktası bu sözleşme. İki taraf da buna uyduğu sürece birbirini beklemeden çalışabilir. Uygulama önce bu sözleşmeyi taklit eden sahte bir servisle geliştirilir; gerçek model hazır olunca uygulamada yalnızca servis adresi değişir.

**Değişiklik kuralı:** Sözleşme yalnızca iki tarafın onayıyla değişir. Her değişiklikte sürüm numarası artırılır ve en alttaki değişiklik geçmişine bir satır eklenir.

---

## Akış

1. Uygulama fotoğrafın EXIF bilgisini siler ve fotoğrafı Supabase Storage'a yükler.
2. Uygulama `sightings` tablosuna bir kayıt açar (`cat_id` boş, durum `pending`).
3. Uygulama `POST /match` çağırır.
4. Servis bir karar ve aday listesi döndürür. Uygulama bu karara göre ekran gösterir.
5. Kullanıcı eşleşmeyi onaylarsa ya da yeni kedi oluşturulursa, uygulama `POST /register` çağırır. Servis o fotoğrafın parmak izini ilgili kediye kaydeder.

---

## `POST /match`

### İstek
```json
{
  "sighting_id": "uuid",
  "image_url": "https://<supabase-storage>/sightings/uuid.jpg",
  "lat": 40.987,
  "lng": 29.025
}
```

| Alan | Tip | Açıklama |
|---|---|---|
| `sighting_id` | string (uuid) | `sightings` tablosundaki kayıt |
| `image_url` | string | Servisin indirebileceği fotoğraf adresi (EXIF temizlenmiş) |
| `lat`, `lng` | number | Fotoğrafın çekildiği konum. Servis, aramayı bu konumun çevresiyle sınırlamak için kullanır. |

### Cevap
```json
{
  "candidates": [
    { "cat_id": "uuid", "score": 0.87 },
    { "cat_id": "uuid", "score": 0.61 }
  ],
  "decision": "ask_user",
  "model_version": "mock-0.1"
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

Eşik değerleri servisin içindedir; uygulama yalnızca `decision` değerine bakar. Başlangıç eşikleri kendi sokak kedisi veri setiyle yapılacak testlerden gelecek ❓.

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
| Fotoğraf indirilemedi | 400 | `{ "error": "image_unreachable" }` |
| Servis içi hata | 500 | `{ "error": "internal" }` |

Uygulama 400 ve 500 hatalarında kullanıcıya "Şu an eşleştiremedik, fotoğrafın kaydedildi" der ve kaydı `pending` durumunda bırakır. Bu kayıt sonradan yeniden denenebilir.

---

## Sahte servisler

| Taraf | Ne yapar? |
|---|---|
| Flutter `MockMatchingService` | `cats` tablosundan rastgele 1–5 aday ve rastgele puan döndürür, 1 saniye bekler. Test için `forcedDecision` parametresiyle dört karar istenen zaman tetiklenebilir. |
| FastAPI sahte servisi | Aynı sözleşmeyi HTTP üzerinden taklit eder. Gerçek model ileride bu servisin fonksiyonlarının içine yerleştirilir. `/docs` adresinden test edilebilir. |

---

## Açık konular ❓
- Servisin barındırılacağı yer ve kimlik doğrulama (uygulama servise nasıl güvenli istek atacak?)
- Konum filtresinin yarıçapı (öneri: 1–2 km)
- Fotoğraf kalitesi düşükse ayrı bir karar değeri gerekli mi?
- Yüz bulanıklaştırma servis tarafında mı yapılacak, ayrı bir adım mı olacak?

---

## Değişiklik geçmişi
| Sürüm | Tarih | Değişiklik |
|---|---|---|
| 0.1 | 21 Ekim 2026 | İlk taslak |
| 0.1 | 3 Aralık 2026 | Taraf tanımı güncellendi (proje bireysel, model tarafı teknik destek); içerik değişmedi |
