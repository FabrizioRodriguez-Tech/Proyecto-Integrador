-- =====================================================================
-- URLs de imágenes de Supabase Storage (bucket público "productos")
--
-- 1) Sube cada imagen al bucket "productos" con EXACTAMENTE el nombre
--    de archivo de la lista de abajo (todas en .jpg).
-- 2) Cambia TU_PROYECTO por el id de tu proyecto de Supabase.
--    Lo ves en la URL de cualquier imagen ("Get URL"), por ejemplo:
--    https://abcdxyz123.supabase.co/storage/v1/object/public/productos/...
--                ^^^^^^^^^^ este es TU_PROYECTO
-- 3) Ejecuta este archivo en pgAdmin (Query Tool, F5).
-- =====================================================================
WITH base AS (
  SELECT 'https://xoxjbrtoavhppwatqdtj.supabase.co/storage/v1/object/public/productos/'::text AS url
),
imagenes (nombre, archivo) AS (VALUES
  ('PlayStation 5 Slim',            'ps5-slim.jpg'),
  ('Nintendo Switch 2',             'switch-2.jpg'),
  ('Xbox Series X',                 'xbox-series-x.jpg'),
  ('Nintendo Switch Lite',          'switch-lite.jpg'),
  ('Mario Kart World',              'mario-kart-world.jpg'),
  ('EA Sports FC 26',               'fc-26.jpg'),
  ('Zelda: Tears of the Kingdom',   'zelda-totk.jpg'),
  ('Minecraft',                     'minecraft.jpg'),
  ('Hollow Knight: Silksong',       'silksong.jpg'),
  ('Marvel''s Spider-Man 2',        'spiderman-2.jpg'),
  ('Grand Theft Auto VI',           'gta-6.jpg'),
  ('Control DualSense',             'dualsense.jpg'),
  ('Control Pro Nintendo Switch 2', 'pro-controller-switch-2.jpg'),
  ('Audífonos gamer inalámbricos',  'audifonos-gamer.jpg'),
  ('Tarjeta microSD 256 GB',        'microsd-256.jpg'),
  ('Figura amiibo Link',            'amiibo-link.jpg'),
  ('Funko Pop Kratos',              'funko-kratos.jpg')
)
UPDATE productos p
SET image_url = base.url || i.archivo
FROM imagenes i, base
WHERE p.nombre = i.nombre AND p.estado = true;

-- Revisar
SELECT nombre, image_url FROM productos WHERE estado = true ORDER BY nombre;
