-- =============================================================================
-- Migration 7: Kedi parmak izleri (pgvector) ve eşleştirme servisi fonksiyonları
-- =============================================================================
-- Eşleştirme servisi (service/) her fotoğraf için 384 sayılık bir parmak izi
-- (embedding) çıkarır. Parmak izleri burada, tam konumun yanında, API'ye kapalı
-- `private` şemasında durur. Uygulama bu tabloya hiç dokunmaz; yalnızca servis,
-- aşağıdaki üç fonksiyonla ve gizli anahtarla (service_role) erişir.

-- ÖĞREN: pgvector, Postgres'e "vector" adlı yeni bir sütun tipi ve iki vektör
-- arasındaki uzaklığı ölçen operatörler ekler. C#'ta float[] tutup benzerliği
-- elle hesaplamak yerine bunu veri tabanı yapar; konum filtresiyle aynı SQL
-- sorgusunda birleşebilmesi tezdeki "konum filtresi" deneyinin temeli.
create extension if not exists vector with schema extensions;

create table private.sighting_embeddings (
  sighting_id uuid primary key references public.sightings (id) on delete cascade,
  -- ÖĞREN: Kedi bağlantısının GÜVENİLİR kopyası. public.sightings.cat_id'yi
  -- kullanıcı yazabiliyor (Sprint 3'te kapanacak açık); buradaki cat_id'yi
  -- yalnızca servis, /register çağrısında yazar. Eşleştirme galerisi yalnızca
  -- bu sütuna bakar, böylece kullanıcı yanlış bir cat_id yazarak galeriyi
  -- bozamaz.
  cat_id uuid references public.cats (id) on delete set null,
  embedding extensions.vector(384) not null,
  -- Hangi model ve ön işlemeyle üretildi? Model değişirse eski ve yeni
  -- parmak izleri karşılaştırılmaz (farklı uzaylarda yaşarlar).
  model_version text not null,
  created_at timestamptz not null default now()
);

create index sighting_embeddings_cat_id_idx on private.sighting_embeddings (cat_id);

-- ÖĞREN: Bilerek vektör indeksi (HNSW) YOK. Sorgu önce konumla 1,5 km'ye
-- daralıyor; geriye kalan birkaç yüz satırı tek tek karşılaştırmak hem hızlı
-- hem de "kesin" sonuç verir. HNSW yaklaşık arama yapar; tezde deney
-- sonuçlarının defterle birebir karşılaştırılabilmesi için kesin arama tercih
-- edildi. Galeri on binlerce satıra çıkınca yeniden değerlendirilecek.

alter table private.sighting_embeddings enable row level security;
revoke all on table private.sighting_embeddings from public, anon, authenticated;
-- RLS politikası yok: istemci rolleri için tablo tamamen kapalı (konum
-- tablosuyla aynı üç kat kilit).

-- -----------------------------------------------------------------------------
-- Yardımcı: görülme bu kullanıcıya mı ait?
-- -----------------------------------------------------------------------------
create function private.assert_sighting_owner(p_sighting_id uuid, p_user_id uuid)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_owner uuid;
begin
  select s.user_id into v_owner
  from public.sightings s
  where s.id = p_sighting_id;

  if not found then
    raise exception 'sighting_not_found' using errcode = 'P0002';
  end if;

  if v_owner is distinct from p_user_id then
    raise exception 'forbidden' using errcode = '42501';
  end if;
end;
$$;

revoke execute on function private.assert_sighting_owner from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- 1) service_sighting_photo(): eşleştirilecek fotoğrafın Storage yolu
-- -----------------------------------------------------------------------------
-- ÖĞREN: Servis fotoğraf adresini istemciden ALMAZ, veri tabanından okur.
-- İstemciden adres almak, servisi istenen her adrese istek atan bir araca
-- çevirirdi (SSRF açığı). Sözleşme v0.2'deki değişikliğin sebebi bu.
create function public.service_sighting_photo(p_sighting_id uuid, p_user_id uuid)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_path text;
begin
  perform private.assert_sighting_owner(p_sighting_id, p_user_id);

  select s.photo_path into v_path
  from public.sightings s
  where s.id = p_sighting_id;

  return v_path;
end;
$$;

-- -----------------------------------------------------------------------------
-- 2) service_save_and_match(): parmak izini kaydet, yakındaki kedilerle karşılaştır
-- -----------------------------------------------------------------------------
create function public.service_save_and_match(
  p_sighting_id uuid,
  p_user_id uuid,
  p_embedding extensions.vector,
  p_model_version text,
  p_radius_m double precision default 1500,
  p_limit integer default 5
)
returns table (cat_id uuid, score double precision)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_location extensions.geography;
begin
  perform private.assert_sighting_owner(p_sighting_id, p_user_id);

  -- Aynı görülme ikinci kez eşleştirilirse parmak izi güncellenir, ama daha
  -- önce /register ile yazılmış cat_id korunur.
  insert into private.sighting_embeddings (sighting_id, embedding, model_version)
  values (p_sighting_id, p_embedding, p_model_version)
  on conflict (sighting_id) do update
    set embedding = excluded.embedding,
        model_version = excluded.model_version;

  -- ÖĞREN: Tam konum yalnızca bu fonksiyonun İÇİNDE kullanılıyor ve
  -- dışarıya hiç dönmüyor (gizlilik kuralı 1). Servis bile koordinatı görmez.
  select l.location into v_location
  from private.sighting_locations l
  where l.sighting_id = p_sighting_id;

  if not found then
    raise exception 'location_not_found' using errcode = 'P0002';
  end if;

  return query
  select
    e.cat_id,
    -- ÖĞREN: <=> kosinüs UZAKLIĞI verir (0 = aynı yön). Defterdeki kosinüs
    -- BENZERLİĞİ = 1 - uzaklık. Bir kedinin birden çok fotoğrafı varsa en
    -- benzeyeni o kedinin puanı olur (max).
    max(1 - (e.embedding operator(extensions.<=>) p_embedding))::double precision as score
  from private.sighting_embeddings e
  join private.sighting_locations l on l.sighting_id = e.sighting_id
  where e.cat_id is not null
    and e.model_version = p_model_version
    and e.sighting_id <> p_sighting_id
    -- ÖĞREN: Konum filtresi. geography tipinde mesafe METRE cinsinden.
    and extensions.st_dwithin(l.location, v_location, p_radius_m)
  group by e.cat_id
  order by 2 desc -- 2. sütun (score); adla yazmak plpgsql değişkeniyle karışır
  limit p_limit;
end;
$$;

-- -----------------------------------------------------------------------------
-- 3) service_register(): onaylanan eşleşmeyi galeriye ekle
-- -----------------------------------------------------------------------------
create function public.service_register(
  p_sighting_id uuid,
  p_user_id uuid,
  p_cat_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.assert_sighting_owner(p_sighting_id, p_user_id);

  if not exists (select 1 from public.cats c where c.id = p_cat_id) then
    raise exception 'cat_not_found' using errcode = 'P0002';
  end if;

  update private.sighting_embeddings
  set cat_id = p_cat_id
  where sighting_id = p_sighting_id;

  if not found then
    -- /match çağrılmadan /register çağrılmış: kaydedilecek parmak izi yok.
    raise exception 'embedding_not_found' using errcode = 'P0002';
  end if;
end;
$$;

-- ÖĞREN: Üç fonksiyon da `public` şemasında (servis onlara REST üzerinden
-- ulaşabilsin diye), ama çalıştırma izni YALNIZCA service_role'de. Postgres
-- yeni fonksiyonlara varsayılan olarak herkese izin verir; revoke satırları
-- olmasa uygulama kullanıcıları bu fonksiyonları çağırabilirdi.
revoke execute on function public.service_sighting_photo from public, anon, authenticated;
revoke execute on function public.service_save_and_match from public, anon, authenticated;
revoke execute on function public.service_register from public, anon, authenticated;
grant execute on function public.service_sighting_photo to service_role;
grant execute on function public.service_save_and_match to service_role;
grant execute on function public.service_register to service_role;
