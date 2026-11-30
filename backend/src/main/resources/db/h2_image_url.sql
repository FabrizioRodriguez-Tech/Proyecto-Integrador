-- Hito 2: columna para la URL pública de la imagen (Supabase Storage)
-- Ejecutar una sola vez en la base market-app-a-26-2 (pgAdmin o psql).
ALTER TABLE productos ADD COLUMN IF NOT EXISTS image_url VARCHAR(500);

-- Ejemplo: guardar la URL que copias con "Get URL" en Supabase
-- UPDATE productos
--    SET image_url = 'https://TU_PROYECTO.supabase.co/storage/v1/object/public/productos/archivo.jpg'
--  WHERE id_producto = 1;

-- Revisar
-- SELECT id_producto, nombre, image_url FROM productos ORDER BY id_producto;
