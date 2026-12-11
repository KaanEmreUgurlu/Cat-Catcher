-- =============================================================================
-- Migration 2: Kediler, görülmeler ve gizli konum
-- =============================================================================
-- Gizlilik kuralları (CLAUDE.md):
--   1. Tam konum asla istemciye gönderilmez.
--   3. Yavru ve hasta kedilerin konumu hiç gösterilmez.
--   4. Haritada kediler nokta değil, sayı rozetli bölgeler olarak görünür.
--
-- Tasarım: Tam konum ayrı bir tabloda, API'ye kapalı `private` şemasında
-- durur. İstemci konumu yalnızca YAZAR (create_sighting fonksiyonuyla), hiçbir
-- yoldan OKUYAMAZ. Harita, kaba bölge sayılarını map_regions() fonksiyonundan
-- alır.

-- -----------------------------------------------------------------------------
-- cats
-- -----------------------------------------------------------------------------
create table public.cats (
  id uuid primary key default gen_random_uuid(),
  -- İsim, öneri ve oylamayla sonradan belirlenir; başta boş olabilir.
  name text check (char_length(name) between 1 and 30),
  discovered_by uuid references public.profiles (id) on delete set null,
  -- Kural 3 için: bu ikisinden biri true ise konum hiçbir yerde gösterilmez.
  is_kitten boolean not null default false,
  needs_care boolean not null default false, -- hasta / yaralı
  legend_score numeric not null default 0,   -- Efsanevilik puanı (Sprint 5)
  first_seen_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

comment on table public.cats is 'Yeniden tanınan her sokak kedisi için bir satır.';

-- Kullanıcı yeni kedi oluştururken legend_score, tarih alanları gibi
-- sunucunun hesapladığı sütunları yazamaz.
revoke all on table public.cats from anon, authenticated;
grant select on table public.cats to authenticated;
grant insert (name, discovered_by, is_kitten, needs_care) on table public.cats to authenticated;
grant all on table public.cats to service_role;

alter table public.cats enable row level security;

create policy "cats: giriş yapan herkes okur"
  on public.cats for select
  to authenticated
  using (true);

-- Yeni kediyi keşfeden kişi oluşturur; "keşfeden" alanına başkasını yazamaz.
create policy "cats: keşfeden kişi oluşturur"
  on public.cats for insert
  to authenticated
  with check ((select auth.uid()) = discovered_by);

-- Update/delete politikası yok: isim ve puan sunucu tarafında güncellenecek.

-- -----------------------------------------------------------------------------
-- sightings: her fotoğraf bir "görülme"
-- -----------------------------------------------------------------------------
create table public.sightings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  -- Eşleştirme bitene kadar boş (eslestirme_api.md, akış adım 2).
  cat_id uuid references public.cats (id) on delete set null,
  photo_path text not null, -- Storage yolu (EXIF temizlenmiş fotoğraf)
  -- ÖĞREN: Postgres'in `enum` tipi yerine text + check kullandık. Enum'a
  -- değer eklemek/silmek zahmetli; check kısıtını değiştirmek tek satır.
  status text not null default 'pending'
    check (status in ('pending', 'matched', 'new_cat', 'no_cat')),
  -- Servisin kararı ve model sürümü tez deneyleri için saklanır.
  match_decision text
    check (match_decision in ('auto_match', 'ask_user', 'new_cat', 'no_cat')),
  model_version text,
  taken_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

comment on table public.sightings is 'Kedi fotoğrafları. Konum burada DEĞİL, private.sighting_locations içinde.';

-- ÖĞREN: Postgres yabancı anahtarlara otomatik indeks KOYMAZ (SQL Server da
-- koymaz). "Bu kedinin fotoğrafları" sorgusu sık olacağı için elle ekliyoruz.
create index sightings_cat_id_idx on public.sightings (cat_id);
create index sightings_user_id_idx on public.sightings (user_id);

-- Insert izni YOK (yalnızca create_sighting() ile). Update yalnızca
-- eşleştirme sonucunu yazan sütunlarda; foto yolu, sahip ve tarih değişmez.
revoke all on table public.sightings from anon, authenticated;
grant select, delete on table public.sightings to authenticated;
grant update (cat_id, status, match_decision, model_version)
  on table public.sightings to authenticated;
grant all on table public.sightings to service_role;

alter table public.sightings enable row level security;

create policy "sightings: giriş yapan herkes okur"
  on public.sightings for select
  to authenticated
  using (true);

-- Insert politikası yok: görülme yalnızca create_sighting() ile oluşur,
-- böylece konumsuz ya da başkası adına kayıt açılamaz.

-- Kullanıcı yalnızca kendi görülmesini günceller (eşleşmeyi onaylayınca
-- cat_id ve status'u yazar).
create policy "sightings: kişi kendi kaydını günceller"
  on public.sightings for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "sightings: kişi kendi kaydını siler"
  on public.sightings for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- -----------------------------------------------------------------------------
-- private.sighting_locations: tam konum (istemciye kapalı)
-- -----------------------------------------------------------------------------
create table private.sighting_locations (
  sighting_id uuid primary key references public.sightings (id) on delete cascade,
  -- ÖĞREN: geography(Point, 4326) = dünya üzerinde enlem/boylam noktası.
  -- 4326, GPS'in kullandığı koordinat sistemi (WGS 84). geography tipinde
  -- mesafeler metre cinsinden hesaplanır (eşleştirme servisi "1–2 km
  -- içindeki kediler" sorgusunda kullanacak).
  location extensions.geography(Point, 4326) not null,
  -- Kaba bölge: ~550 m'lik ızgara hücresinin merkezi. Harita bunu kullanır.
  region_lat numeric(7, 4) not null,
  region_lng numeric(7, 4) not null
);

-- ÖĞREN: GiST = mekânsal indeks. "Şu noktaya 2 km içindekiler" sorgusunu
-- tüm tabloyu taramadan yapar (B-tree bunu yapamaz).
create index sighting_locations_location_idx
  on private.sighting_locations using gist (location);
create index sighting_locations_region_idx
  on private.sighting_locations (region_lat, region_lng);

-- Şema zaten kapalı; yine de tabloda RLS açık ve politikasız, istemci
-- rollerine de hiçbir izin yok: üç kat kilit.
alter table private.sighting_locations enable row level security;
revoke all on table private.sighting_locations from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- Kaba bölge hesabı
-- -----------------------------------------------------------------------------
-- ÖĞREN: Izgara: enlemde 0,005° ≈ 555 m, İstanbul enleminde (41°) boylamda
-- 0,0065° ≈ 545 m. Nokta, içine düştüğü hücrenin MERKEZİNE yuvarlanır;
-- böylece haritada gösterilen nokta kedinin gerçek yerinden en fazla
-- ~390 m uzakta, ama hiçbir zaman tam yerinde değildir.
-- `immutable`: aynı girdiye hep aynı çıktı; Postgres sonucu önbelleğe alabilir.
create function private.snap_to_region(lat double precision, lng double precision)
returns table (region_lat numeric, region_lng numeric)
language sql
immutable
set search_path = ''
as $$
  select
    round((floor(lat / 0.005) * 0.005 + 0.0025)::numeric, 4),
    round((floor(lng / 0.0065) * 0.0065 + 0.00325)::numeric, 4);
$$;

revoke execute on function private.snap_to_region from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- create_sighting(): istemcinin görülme açtığı TEK yol
-- -----------------------------------------------------------------------------
-- ÖĞREN: Supabase'de public şemadaki fonksiyonlar API'den çağrılabilir
-- (Flutter'da: supabase.rpc('create_sighting', params: {...})).
-- C#/SQL Server'daki stored procedure'ın karşılığı. security definer olduğu
-- için RLS'i aşar ve private şemaya yazabilir; bu yüzden içindeki her
-- kontrol bizim sorumluluğumuzda.
create function public.create_sighting(
  p_photo_path text,
  p_lat double precision,
  p_lng double precision,
  p_taken_at timestamptz default now()
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_sighting_id uuid;
begin
  if v_user_id is null then
    raise exception 'Giriş yapılmamış' using errcode = '42501';
  end if;

  if p_lat not between -90 and 90 or p_lng not between -180 and 180 then
    raise exception 'Geçersiz koordinat' using errcode = '22023';
  end if;

  insert into public.sightings (user_id, photo_path, taken_at)
  values (v_user_id, p_photo_path, p_taken_at)
  returning id into v_sighting_id;

  insert into private.sighting_locations (sighting_id, location, region_lat, region_lng)
  select
    v_sighting_id,
    -- ÖĞREN: Dikkat, ST_MakePoint önce BOYLAM (x), sonra ENLEM (y) alır.
    -- Ters yazmak en yaygın PostGIS hatası.
    extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography,
    r.region_lat,
    r.region_lng
  from private.snap_to_region(p_lat, p_lng) as r;

  -- Dönüşte koordinat YOK, yalnızca id: kural 1.
  return v_sighting_id;
end;
$$;

-- ÖĞREN: Postgres yeni fonksiyonlarda EXECUTE iznini herkese (PUBLIC) verir.
-- Önce herkesten alıp yalnızca giriş yapmış kullanıcılara veriyoruz.
revoke execute on function public.create_sighting from public, anon;
grant execute on function public.create_sighting to authenticated;

-- -----------------------------------------------------------------------------
-- Kedi eşlenince "son görülme" tarihini güncelle
-- -----------------------------------------------------------------------------
create function private.touch_cat_last_seen()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.cat_id is not null and new.cat_id is distinct from old.cat_id then
    update public.cats
       set last_seen_at = greatest(last_seen_at, new.taken_at)
     where id = new.cat_id;
  end if;
  return new;
end;
$$;

create trigger on_sighting_cat_assigned
  after update of cat_id on public.sightings
  for each row execute function private.touch_cat_last_seen();

revoke execute on function private.touch_cat_last_seen from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- map_regions(): haritanın okuduğu tek kaynak
-- -----------------------------------------------------------------------------
-- Her bölge hücresi için o hücrede görülmüş farklı kedi sayısını döndürür.
-- Yavru ve bakıma muhtaç kediler (kural 3) ve henüz eşleşmemiş fotoğraflar
-- sayılmaz.
create function public.map_regions()
returns table (region_lat numeric, region_lng numeric, cat_count bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select l.region_lat, l.region_lng, count(distinct s.cat_id)
  from private.sighting_locations l
  join public.sightings s on s.id = l.sighting_id
  join public.cats c on c.id = s.cat_id
  where not c.is_kitten
    and not c.needs_care
    -- Yetki zaten yalnızca authenticated'da; fonksiyon içinde de kontrol
    -- (Supabase güvenlik kuralı: security definer'da auth.uid() denetimi).
    and (select auth.uid()) is not null
  group by l.region_lat, l.region_lng;
$$;

revoke execute on function public.map_regions from public, anon;
grant execute on function public.map_regions to authenticated;
