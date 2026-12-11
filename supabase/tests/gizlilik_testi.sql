-- =============================================================================
-- Gizlilik ve yetki testi (elle çalıştırılır)
-- =============================================================================
-- Nasıl: Supabase Dashboard → SQL Editor'e yapıştır ve çalıştır.
-- Sonuç bir HATA mesajı olarak döner: "TEST SONUCU (geri alındı): ..."
-- ÖĞREN: Bilerek hata fırlatıyoruz; hata, DO bloğunun içindeki her şeyi geri
-- alır (rollback). Böylece sahte kullanıcı ve kediler veri tabanında kalmaz.
-- Satırların hiçbirinde "HATA!" görmemelisin.
--
-- ÖĞREN: Rol taklidi. set_config('role', 'authenticated') ile o andan sonra
-- sorgular uygulamadaki giriş yapmış bir kullanıcının yetkisiyle çalışır;
-- request.jwt.claims ise auth.uid()'nin okuduğu "kimlik kartı"dır.

do $$
declare
  uid uuid := gen_random_uuid();
  sid uuid;
  cid uuid;
  n int;
  rlat numeric; rlng numeric;
  msg text := '';
begin
  insert into auth.users (id, instance_id, aud, role, email, raw_user_meta_data, created_at, updated_at)
  values (uid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
          'rls-test@example.invalid', '{"username":"Test_Kedi","display_name":"Test"}', now(), now());
  select count(*) into n from public.profiles where id = uid and username = 'test_kedi';
  msg := msg || E'\n1 profil tetikleyicisi: ' || n;

  -- Giriş yapmış kullanıcı gibi davran
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);

  sid := public.create_sighting('test/foto.jpg', 40.98712, 29.02534);
  msg := msg || E'\n2 create_sighting id döndü: ' || (sid is not null);

  begin
    perform * from private.sighting_locations;
    msg := msg || E'\n3 tam konum okuma: GEÇTİ (HATA!)';
  exception when insufficient_privilege then
    msg := msg || E'\n3 tam konum okuma: reddedildi';
  end;

  begin
    insert into public.sightings (user_id, photo_path) values (uid, 'x');
    msg := msg || E'\n4 doğrudan sightings insert: GEÇTİ (HATA!)';
  exception when insufficient_privilege then
    msg := msg || E'\n4 doğrudan sightings insert: reddedildi';
  end;

  begin
    update public.sightings set photo_path = 'y' where id = sid;
    msg := msg || E'\n5 photo_path güncelleme: GEÇTİ (HATA!)';
  exception when insufficient_privilege then
    msg := msg || E'\n5 photo_path güncelleme: reddedildi';
  end;

  insert into public.cats (name, discovered_by) values ('Tarçın', uid) returning id into cid;
  update public.sightings set cat_id = cid, status = 'matched' where id = sid;
  select count(*) into n from public.map_regions();
  msg := msg || E'\n6 map_regions (normal kedi) bölge sayısı: ' || n;

  begin
    update public.cats set legend_score = 999 where id = cid;
    get diagnostics n = row_count;
    msg := msg || E'\n7 legend_score güncelleme: GEÇTİ (HATA!) satır=' || n;
  exception when insufficient_privilege then
    msg := msg || E'\n7 legend_score güncelleme: reddedildi';
  end;

  -- Yavru olarak işaretle (yönetici olarak), sonra tekrar kullanıcı
  perform set_config('role', 'none', true);
  update public.cats set is_kitten = true where id = cid;
  perform set_config('role', 'authenticated', true);
  select count(*) into n from public.map_regions();
  msg := msg || E'\n8 map_regions (yavru) bölge sayısı: ' || n;

  -- Giriş yapmamış kullanıcı (anon)
  perform set_config('role', 'anon', true);
  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  begin
    perform * from public.cats;
    msg := msg || E'\n9 anon cats okuma: GEÇTİ (HATA!)';
  exception when insufficient_privilege then
    msg := msg || E'\n9 anon cats okuma: reddedildi';
  end;
  begin
    perform public.map_regions();
    msg := msg || E'\n10 anon map_regions: GEÇTİ (HATA!)';
  exception when insufficient_privilege then
    msg := msg || E'\n10 anon map_regions: reddedildi';
  end;

  perform set_config('role', 'none', true);
  select region_lat, region_lng into rlat, rlng from private.sighting_locations where sighting_id = sid;
  msg := msg || E'\n11 gerçek 40.98712, 29.02534 -> bölge ' || rlat || ', ' || rlng;

  raise exception 'TEST SONUCU (geri alındı):%', msg;
end $$;
