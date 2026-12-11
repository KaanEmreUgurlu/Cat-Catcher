-- =============================================================================
-- Migration 4: Eksik yabancı anahtar indeksleri
-- =============================================================================
-- Supabase performans denetimi (advisors, lint 0001) iki yabancı anahtarın
-- indeksiz kaldığını buldu.
-- ÖĞREN: Migration 2 ve 3 uzak projeye uygulandığı için onları düzenlemiyoruz;
-- düzeltme yeni bir migration olarak gelir.

-- "Bu kullanıcının keşfettiği kediler" (profil ekranı, KediDex) ve kullanıcı
-- silinince `on delete set null` işleminin hızlı çalışması için.
create index cats_discovered_by_idx on public.cats (discovered_by);

-- "Benim önerilerim" ve kullanıcı silinince cascade için.
create index name_suggestions_user_id_idx on public.name_suggestions (user_id);
