-- =============================================================================
-- Migration 3: İsim önerileri, takip ve refah bildirimleri
-- =============================================================================

-- -----------------------------------------------------------------------------
-- name_suggestions + name_votes
-- -----------------------------------------------------------------------------
create table public.name_suggestions (
  id uuid primary key default gen_random_uuid(),
  cat_id uuid not null references public.cats (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 30),
  created_at timestamptz not null default now()
);

-- ÖĞREN: İfade üzerine benzersiz indeks: "Tarçın" ve "tarçın" aynı kediye
-- iki kez önerilemez. Düz `unique (cat_id, name)` büyük/küçük harfi ayırırdı.
create unique index name_suggestions_cat_name_uidx
  on public.name_suggestions (cat_id, lower(trim(name)));

revoke all on table public.name_suggestions from anon, authenticated;
grant select, delete on table public.name_suggestions to authenticated;
grant insert (cat_id, user_id, name) on table public.name_suggestions to authenticated;
grant all on table public.name_suggestions to service_role;

alter table public.name_suggestions enable row level security;

create policy "name_suggestions: giriş yapan herkes okur"
  on public.name_suggestions for select
  to authenticated
  using (true);

create policy "name_suggestions: kişi kendi adına önerir"
  on public.name_suggestions for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "name_suggestions: kişi kendi önerisini siler"
  on public.name_suggestions for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- ÖĞREN: Oyları sayaç sütunu yerine ayrı tabloda tutuyoruz. Birleşik birincil
-- anahtar (suggestion_id, user_id) "bir kişi bir öneriye bir kez oy verir"
-- kuralını veri tabanı seviyesinde garanti eder. Sayaçla bunu yapamazdık.
create table public.name_votes (
  suggestion_id uuid not null references public.name_suggestions (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (suggestion_id, user_id)
);

create index name_votes_user_id_idx on public.name_votes (user_id);

revoke all on table public.name_votes from anon, authenticated;
grant select, delete on table public.name_votes to authenticated;
grant insert (suggestion_id, user_id) on table public.name_votes to authenticated;
grant all on table public.name_votes to service_role;

alter table public.name_votes enable row level security;

create policy "name_votes: giriş yapan herkes okur"
  on public.name_votes for select
  to authenticated
  using (true);

create policy "name_votes: kişi kendi oyunu verir"
  on public.name_votes for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "name_votes: kişi kendi oyunu geri alır"
  on public.name_votes for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- -----------------------------------------------------------------------------
-- follows: takip edilen kediler
-- -----------------------------------------------------------------------------
create table public.follows (
  user_id uuid not null references public.profiles (id) on delete cascade,
  cat_id uuid not null references public.cats (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, cat_id)
);

-- Birincil anahtar user_id ile başladığı için "benim takiplerim" sorgusu
-- hızlı. "Bu kediyi kimler takip ediyor" (bildirim gönderirken) için:
create index follows_cat_id_idx on public.follows (cat_id);

revoke all on table public.follows from anon, authenticated;
grant select, delete on table public.follows to authenticated;
grant insert (user_id, cat_id) on table public.follows to authenticated;
grant all on table public.follows to service_role;

alter table public.follows enable row level security;

-- Kim hangi kediyi takip ediyor bilgisi kişisel: yalnızca kendin görürsün.
create policy "follows: kişi kendi takiplerini görür"
  on public.follows for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "follows: kişi takip eder"
  on public.follows for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "follows: kişi takibi bırakır"
  on public.follows for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- -----------------------------------------------------------------------------
-- welfare_reports: refah bildirimleri
-- -----------------------------------------------------------------------------
create table public.welfare_reports (
  id uuid primary key default gen_random_uuid(),
  cat_id uuid not null references public.cats (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind text not null
    check (kind in ('injured', 'sick', 'hungry', 'missing', 'other')),
  note text check (char_length(note) <= 500),
  status text not null default 'open'
    check (status in ('open', 'resolved')),
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  -- ÖĞREN: Satır içi tutarlılık kuralı: "çözüldü" ise çözülme tarihi dolu,
  -- "açık" ise boş olmak zorunda. Uygulama kodu hata yapsa bile veri bozulmaz.
  check ((status = 'resolved') = (resolved_at is not null))
);

create index welfare_reports_cat_id_idx on public.welfare_reports (cat_id);
create index welfare_reports_user_id_idx on public.welfare_reports (user_id);

-- Bildirimi açan kişi yalnızca durumunu değiştirebilir; türü ve notu sonradan
-- değiştirilemez (kayıt güvenilir kalsın).
revoke all on table public.welfare_reports from anon, authenticated;
grant select on table public.welfare_reports to authenticated;
grant insert (cat_id, user_id, kind, note) on table public.welfare_reports to authenticated;
grant update (status, resolved_at) on table public.welfare_reports to authenticated;
grant all on table public.welfare_reports to service_role;

alter table public.welfare_reports enable row level security;

create policy "welfare_reports: giriş yapan herkes okur"
  on public.welfare_reports for select
  to authenticated
  using (true);

create policy "welfare_reports: kişi kendi adına bildirir"
  on public.welfare_reports for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

-- Bildirimi açan kişi "çözüldü" olarak işaretleyebilir.
create policy "welfare_reports: kişi kendi bildirimini günceller"
  on public.welfare_reports for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
