-- =============================================================================
-- Migration 1: Uzantılar ve kullanıcı profilleri
-- =============================================================================
-- ÖĞREN: Migration = şema değişikliğinin sıralı, tekrar üretilebilir SQL
-- dosyası (EF Core migration'larının SQL hâli). Dosya adındaki zaman damgası
-- sırayı belirler. Uygulanmış bir migration ASLA düzenlenmez; değişiklik
-- gerekiyorsa yeni bir migration yazılır.

-- PostGIS: coğrafi veri tipleri (geography) ve fonksiyonları (ST_DWithin...).
-- Supabase'de uzantılar `extensions` şemasına kurulur, `public` temiz kalır.
create extension if not exists postgis with schema extensions;

-- ÖĞREN: `private` şeması API'ye açık DEĞİL (config.toml'da yalnızca `public`
-- açık). İstemcinin asla görmemesi gereken veriler (tam konum) burada durur.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- profiles: her kullanıcı için bir satır
-- -----------------------------------------------------------------------------
-- auth.users Supabase'in kendi tablosu (e-posta, şifre özeti...). Ona dokunmayız;
-- uygulamaya özgü bilgileri bu tabloda tutar, id'yi birebir eşleriz.
create table public.profiles (
  -- ÖĞREN: `on delete cascade`: kullanıcı hesabını silerse profili de silinir
  -- (KVKK/GDPR "unutulma hakkı" için gerekli).
  id uuid primary key references auth.users (id) on delete cascade,
  username text unique
    -- Küçük harf, rakam, alt çizgi; 3–20 karakter.
    check (username ~ '^[a-z0-9_]{3,20}$'),
  display_name text check (char_length(display_name) between 1 and 40),
  avatar_path text, -- Storage içindeki yol; Sprint 2'de kullanılacak.
  created_at timestamptz not null default now()
);

comment on table public.profiles is 'Uygulama kullanıcıları (auth.users ile 1-1).';

-- ÖĞREN: İki katmanlı erişim. GRANT "bu role tabloya kapı açık mı?",
-- RLS "kapıdan girince hangi satırlar?" sorusunu cevaplar. Supabase yeni
-- projelerde tabloları API'ye otomatik açmıyor; bu yüzden izinleri her
-- tabloda açıkça ve en az yetkiyle veriyoruz. Önce hepsini kapatıp
-- (revoke) sonra yalnızca gerekeni açmak, projenin varsayılanı ne olursa
-- olsun aynı sonucu verir.
-- `update (username, ...)` sütun düzeyinde izin: kullanıcı id'sini ya da
-- created_at'i değiştiremez.
revoke all on table public.profiles from anon, authenticated;
grant select on table public.profiles to authenticated;
grant update (username, display_name, avatar_path) on table public.profiles to authenticated;
grant all on table public.profiles to service_role;

-- ÖĞREN: RLS açılınca, politika yazılmayan her işlem REDDEDİLİR.
-- "Varsayılan kapalı, izin verileni aç" yaklaşımı. Bunu unutmak, tablonun tüm
-- internete açık kalması demek: Supabase'de en sık yapılan güvenlik hatası.
alter table public.profiles enable row level security;

-- Giriş yapmış herkes profilleri görebilir (kullanıcı adı, avatar).
create policy "profiles: giriş yapan herkes okur"
  on public.profiles for select
  to authenticated
  using (true);

-- ÖĞREN: auth.uid() = isteği yapan kullanıcının id'si (JWT'den gelir).
-- `using` hangi satırlara dokunulabileceğini, `with check` yeni değerin
-- geçerli olup olmadığını denetler. İkisi birlikte: "yalnızca kendi
-- satırını güncelle ve id'sini başkasınınkine çeviremezsin".
-- (select auth.uid()) parantezi performans içindir: fonksiyon satır başına
-- değil, sorgu başına bir kez çalışır.
create policy "profiles: kişi kendi profilini günceller"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Insert ve delete politikası yok: profil aşağıdaki tetikleyiciyle oluşur,
-- hesap silinince cascade ile gider.

-- -----------------------------------------------------------------------------
-- Kayıt olunca profili otomatik oluştur
-- -----------------------------------------------------------------------------
-- ÖĞREN: `security definer` fonksiyonu, çağıranın değil SAHİBİNİN
-- (postgres) yetkisiyle çalışır; RLS'i aşar. Bu yüzden:
--   1) yalnızca dar, belirli bir işi yapmalı,
--   2) `set search_path = ''` ile şema adları hep açıkça yazılmalı;
--      yoksa biri aynı adla sahte bir tablo/fonksiyon koyup kandırabilir.
create function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, username, display_name)
  values (
    new.id,
    -- Kayıt ekranı bu bilgileri signUp(data: {...}) ile gönderecek.
    lower(new.raw_user_meta_data ->> 'username'),
    new.raw_user_meta_data ->> 'display_name'
  );
  return new;
end;
$$;

-- ÖĞREN: Tetikleyici (trigger) = SQL Server'daki AFTER INSERT trigger'ın
-- aynısı. `new` eklenen satırı temsil eder (SQL Server'daki `inserted`).
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

revoke execute on function private.handle_new_user from public, anon, authenticated;
