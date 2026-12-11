---
title: Cat Catcher Matching
emoji: 🐱
colorFrom: green
colorTo: yellow
sdk: docker
app_port: 7860
pinned: false
---

# Cat Catcher: eşleştirme servisi

Kullanıcının çektiği fotoğraftaki kedinin daha önce görülüp görülmediğine karar veren FastAPI servisi.
Sözleşme: [`docs/eslestirme_api.md`](../docs/eslestirme_api.md) (v0.2).
(Üstteki `---` bloğu Hugging Face Spaces ayarıdır; GitHub'da tablo olarak görünür.)

## Nasıl çalışır?

1. Uygulama `POST /match` çağırır; gövdede yalnızca `sighting_id`, başlıkta kullanıcının oturum anahtarı (JWT) var.
2. Servis anahtarı Supabase Auth'a doğrulatır ve görülmenin bu kullanıcıya ait olduğunu kontrol eder.
3. Fotoğrafı Storage'dan kendisi indirir (adresi istemciden almaz).
4. Görüntü işleme hattı ([`notebooks/kedi_tanima_testi.ipynb`](notebooks/kedi_tanima_testi.ipynb) ile birebir aynı):
   döndürmeyi düzelt → 800 px'e küçült → YOLOv8n ile kediyi bul → kutuyu %10 büyütüp kırp → 224×224 → DINOv2-S → 384 sayılık, uzunluğu 1 olan parmak izi.
5. Parmak izi Supabase'de `private.sighting_embeddings` tablosuna yazılır ve **1,5 km içindeki** kayıtlı kedilerle karşılaştırılır (migration 7, `service_save_and_match`).
6. En benzer kedinin puanına göre karar: `> 0.792` otomatik eşleş, `0.744–0.792` kullanıcıya sor, altı yeni kedi.

| Dosya | Ne yapar |
|---|---|
| `app/main.py` | Uç noktalar (`/health`, `/match`, `/register`), hata kodları |
| `app/pipeline.py` | Görüntü işleme hattı (defterin kopyası) |
| `app/decision.py` | Eşiklere göre karar |
| `app/supabase_gateway.py` | Supabase'e giden tüm istekler |
| `app/config.py` | Ortam değişkenleri ve varsayılan eşikler |

## Yerelde test (model gerekmez)

```bash
cd service
py -3.13 -m venv .venv
.venv/Scripts/python -m pip install -r requirements-dev.txt
.venv/Scripts/python -m pytest
```

Testler gerçek model ve Supabase yerine sahtelerini kullanır; torch kurulmaz.

## Hugging Face Spaces'e kurulum

1. huggingface.co'da ücretsiz hesap → **New Space** → SDK: **Docker**, donanım: **CPU basic (free)**, görünürlük: **Private**.
2. Space → **Settings → Variables and secrets** → iki **secret** ekle:
   - `SUPABASE_URL` = `https://hglmgfnltftqglxxqlpm.supabase.co`
   - `SUPABASE_SECRET_KEY` = Supabase Dashboard → Project Settings → API Keys → **Secret key** (`sb_secret_...`)
3. Bu klasörün içeriğini (`service/`) Space'in git deposuna gönder. İlk derleme ~10 dakika sürer (torch ve modeller iniyor).
4. `https://<kullanıcı>-<space>.hf.space/health` adresi `{"ok": true, ...}` döndürmeli.

**Bilinen sınırlar (ücretsiz katman):** 48 saat istek gelmezse Space uyur, ilk istek ~1 dakika sürebilir. Fotoğraf başına işlem ~1–2 sn (CPU).

## Lisans notu

`ultralytics` (YOLOv8) **AGPL-3.0** lisanslıdır: ağ üzerinden sunulan bir serviste kullanılırsa servisin kaynak kodu açık olmalıdır. Proje deposu herkese açık olduğu sürece sorun yok; depo kapatılırsa bu yeniden değerlendirilmeli.
