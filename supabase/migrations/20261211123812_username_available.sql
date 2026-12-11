-- =============================================================================
-- Migration 5: Kayıt ekranı için kullanıcı adı kontrolü
-- =============================================================================
-- Kayıt sırasında kullanıcı henüz giriş yapmamıştır (anon) ve profiles
-- tablosunu okuyamaz. Bu fonksiyon yalnızca "bu ad boşta mı?" sorusuna
-- evet/hayır cevabı verir.
-- ÖĞREN: Neden anon'a profiles tablosunda select izni vermedik? O zaman
-- giriş yapmamış herkes TÜM kullanıcı adlarının listesini çekebilirdi.
-- Fonksiyon yalnızca tek bir adı sorgulatır; liste sızdırmaz.
-- Bilinçli olarak `security definer` ve anon'a açık: Supabase denetimi bunu
-- uyarı olarak gösterecek (lint 0028); kararın gerekçesi bu yorum.

create function public.is_username_available(p_username text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select not exists (
    select 1 from public.profiles where username = lower(trim(p_username))
  );
$$;

revoke execute on function public.is_username_available from public;
grant execute on function public.is_username_available to anon, authenticated;
