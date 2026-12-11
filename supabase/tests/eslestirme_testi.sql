-- =============================================================================
-- Eşleştirme (migration 7) testi — elle çalıştırılır
-- =============================================================================
-- Nasıl: Supabase Dashboard → SQL Editor'e yapıştır ve çalıştır.
-- Sonuç bir HATA mesajı olarak döner: "TEST SONUCU (geri alındı): ..."
-- Bilerek hata fırlatıyoruz; böylece sahte kullanıcılar, kediler ve parmak
-- izleri veri tabanında kalmaz (bkz. gizlilik_testi.sql).
-- Satırların hiçbirinde "HATA!" görmemelisin.
--
-- Senaryo: A kullanıcısı Kadıköy'de Tarçın'ı, 13 km ötede Sarıyer'de Pamuk'u
-- kaydetmiş. Sonra Tarçın'ın 200 m yakınında yeni bir fotoğraf çekiyor.
-- Gerçek model yerine elle kurulmuş 384 boyutlu vektörler kullanılıyor:
--   v(a) = [cos a, sin a, 0, 0, ...]  →  v(0) ile v(a) arasındaki benzerlik = cos a

do $$
declare
  a_uid uuid := gen_random_uuid();
  b_uid uuid := gen_random_uuid();
  s_tarcin uuid; s_pamuk uuid; s_yeni uuid; s_bos uuid;
  c_tarcin uuid; c_pamuk uuid;
  zeros text := repeat(',0', 382);
  v_ref text := '[1,0' || zeros || ']';
  v_yakin text := '[0.95,0.3122499' || zeros || ']'; -- referansa benzerlik ≈ 0,95
  r record;
  n int;
  msg text := '';
begin
  insert into auth.users (id, instance_id, aud, role, email, raw_user_meta_data, created_at, updated_at)
  values
    (a_uid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'esl-a@example.invalid', '{"username":"esl_test_a","display_name":"A"}', now(), now()),
    (b_uid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'esl-b@example.invalid', '{"username":"esl_test_b","display_name":"B"}', now(), now());

  -- --- A kullanıcısı olarak: görülmeler ve kediler --------------------------
  perform set_config('request.jwt.claims', json_build_object('sub', a_uid, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);

  s_tarcin := public.create_sighting('t/tarcin.jpg', 40.98712, 29.02534); -- Kadıköy
  s_pamuk  := public.create_sighting('t/pamuk.jpg', 41.10000, 29.05000);  -- Sarıyer (~13 km)
  s_yeni   := public.create_sighting('t/yeni.jpg', 40.98890, 29.02600);   -- Tarçın'a ~200 m
  s_bos    := public.create_sighting('t/bos.jpg', 40.98700, 29.02500);
  insert into public.cats (name, discovered_by) values ('Tarçın', a_uid) returning id into c_tarcin;
  insert into public.cats (name, discovered_by) values ('Pamuk', a_uid) returning id into c_pamuk;

  -- Uygulama kullanıcısı servis fonksiyonlarını çağıramamalı
  begin
    perform public.service_save_and_match(s_tarcin, a_uid, v_ref::extensions.vector, 'test-v1');
    msg := msg || E'\n1 kullanıcı servis fonksiyonunu çağırdı: GEÇTİ (HATA!)';
  exception when insufficient_privilege then
    msg := msg || E'\n1 kullanıcı servis fonksiyonunu çağıramıyor: reddedildi';
  end;

  begin
    perform * from private.sighting_embeddings;
    msg := msg || E'\n2 kullanıcı parmak izlerini okudu: GEÇTİ (HATA!)';
  exception when insufficient_privilege then
    msg := msg || E'\n2 kullanıcı parmak izlerini okuyamıyor: reddedildi';
  end;

  -- --- Servis olarak (service_role) -----------------------------------------
  perform set_config('role', 'service_role', true);

  select count(*) into n from public.service_save_and_match(s_tarcin, a_uid, v_ref::extensions.vector, 'test-v1');
  msg := msg || E'\n3 boş galeride aday sayısı: ' || n || ' (beklenen 0 → new_cat)';
  perform public.service_register(s_tarcin, a_uid, c_tarcin);

  -- Pamuk: AYNI vektör ama 13 km uzakta
  perform public.service_save_and_match(s_pamuk, a_uid, v_ref::extensions.vector, 'test-v1');
  perform public.service_register(s_pamuk, a_uid, c_pamuk);

  -- Yeni fotoğraf, Tarçın'ın 200 m yakınında
  n := 0;
  for r in select * from public.service_save_and_match(s_yeni, a_uid, v_yakin::extensions.vector, 'test-v1') loop
    n := n + 1;
    msg := msg || E'\n4 aday: ' || case r.cat_id when c_tarcin then 'Tarçın' when c_pamuk then 'Pamuk (HATA! 13 km uzakta)' else '?' end
           || ' puan=' || round(r.score::numeric, 3);
  end loop;
  msg := msg || E'\n5 aday sayısı: ' || n || ' (beklenen 1; Pamuk konum filtresine takılmalı)';

  select count(*) into n from public.service_save_and_match(s_yeni, a_uid, v_yakin::extensions.vector, 'baska-model');
  msg := msg || E'\n6 farklı model sürümüyle aday: ' || n || ' (beklenen 0)';

  select count(*) into n
  from public.service_save_and_match(s_yeni, a_uid, v_yakin::extensions.vector, 'test-v1', 20000);
  msg := msg || E'\n7 yarıçap 20 km iken aday: ' || n || ' (beklenen 2)';

  -- Sahiplik ve hata durumları
  begin
    perform public.service_save_and_match(s_yeni, b_uid, v_yakin::extensions.vector, 'test-v1');
    msg := msg || E'\n8 B, A''nın görülmesini eşleştirdi: GEÇTİ (HATA!)';
  exception when insufficient_privilege then
    msg := msg || E'\n8 B, A''nın görülmesini eşleştiremiyor: reddedildi';
  end;

  begin
    perform public.service_register(s_bos, a_uid, c_tarcin);
    msg := msg || E'\n9 /match olmadan register: GEÇTİ (HATA!)';
  exception when no_data_found then
    msg := msg || E'\n9 /match olmadan register: ' || sqlerrm;
  end;

  begin
    perform public.service_register(s_yeni, a_uid, gen_random_uuid());
    msg := msg || E'\n10 olmayan kediye register: GEÇTİ (HATA!)';
  exception when no_data_found then
    msg := msg || E'\n10 olmayan kediye register: ' || sqlerrm;
  end;

  begin
    perform public.service_sighting_photo(gen_random_uuid(), a_uid);
    msg := msg || E'\n11 olmayan görülme: GEÇTİ (HATA!)';
  exception when no_data_found then
    msg := msg || E'\n11 olmayan görülme: ' || sqlerrm;
  end;

  -- Kullanıcı sightings.cat_id'yi değiştirse galeri etkilenmemeli
  perform set_config('role', 'authenticated', true);
  update public.sightings set cat_id = c_pamuk where id = s_tarcin;
  perform set_config('role', 'service_role', true);
  for r in select * from public.service_save_and_match(s_yeni, a_uid, v_yakin::extensions.vector, 'test-v1') loop
    msg := msg || E'\n12 kullanıcı cat_id''yi değiştirdikten sonra aday: '
           || case r.cat_id when c_tarcin then 'Tarçın (galeri etkilenmedi)' else 'Pamuk (HATA!)' end;
  end loop;

  raise exception 'TEST SONUCU (geri alındı): %', msg;
end $$;
