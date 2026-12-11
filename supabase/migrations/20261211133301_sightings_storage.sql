-- =============================================================================
-- Migration 6: Görülme fotoğrafları için Storage alanı (bucket)
-- =============================================================================
-- ÖĞREN: Supabase Storage'daki dosyalar aslında bir Postgres tablosunun
-- (storage.objects) satırlarıdır; erişim de tablolardaki gibi RLS ile
-- denetlenir. Bucket "private": dosyaya herkese açık bir adresle değil,
-- yalnızca giriş yapmış kullanıcının yetkisiyle ya da süreli imzalı
-- bağlantıyla (signed URL) ulaşılır.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'sightings',
  'sightings',
  false,
  5 * 1024 * 1024,          -- 5 MB üst sınır (uygulama ~1 MB'a sıkıştırıyor)
  array['image/jpeg']       -- uygulama her fotoğrafı JPEG'e çevirip yüklüyor
);

-- Yol kuralı: sightings/<kullanıcı_id>/<rastgele_id>.jpg
-- ÖĞREN: storage.foldername(name)[1] yolun ilk klasörünü verir. Kullanıcı
-- yalnızca KENDİ id'sinin klasörüne yükleyebilir; başkası adına dosya koyamaz.
create policy "sightings: kişi kendi klasörüne yükler"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'sightings'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- Kedi fotoğrafları uygulamada herkese gösterilir (kedi profili, galeri).
-- ÖĞREN: allow_any_operation ile yalnızca "tek dosyayı oku" işlemlerine izin
-- veriyoruz; klasör LİSTELEME izni yok. Böylece kimse bucket'taki tüm
-- dosyaların listesini çekemez, ancak adını bildiği fotoğrafı açabilir.
create policy "sightings: giriş yapan herkes fotoğrafı okur"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'sightings'
    and storage.allow_any_operation(
      array['object.get_authenticated_info', 'object.get_authenticated']
    )
  );

create policy "sightings: kişi kendi fotoğrafını siler"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'sightings'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- Update politikası yok: yüklenen fotoğraf değiştirilemez (yalnızca silinir).
