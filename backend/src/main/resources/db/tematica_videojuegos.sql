-- =====================================================================
-- Cambio de temática: tienda de VIDEOJUEGOS (autorizado por el profesor)
-- Ejecutar UNA sola vez en pgAdmin sobre la base market-app-a-26-2.
--
-- No borramos nada: los productos y categorías anteriores se desactivan
-- (estado = false). Así no se rompen las compras que ya los usan y la
-- app solo muestra los productos activos.
-- =====================================================================
BEGIN;

-- 1) Desactivar la temática anterior
UPDATE productos  SET estado = false;
UPDATE categorias SET estado = false;

-- 2) Nuevas categorías
INSERT INTO categorias (descripcion, estado) VALUES
  ('Consolas',       true),
  ('Videojuegos',    true),
  ('Accesorios',     true),
  ('Coleccionables', true);

-- 3) Nuevos productos (17). Varios con stock < 50 para ver "Poco stock".
INSERT INTO productos (nombre, id_categoria, codigo_barras, precio_venta, cantidad_stock, estado, image_url)
SELECT p.nombre, c.id_categoria, p.codigo, p.precio, p.stock, true, NULL
FROM (VALUES
  -- Consolas
  ('PlayStation 5 Slim',              'Consolas',       '7501000000101', 11999.00,  25),
  ('Nintendo Switch 2',               'Consolas',       '7501000000102',  9499.00,  40),
  ('Xbox Series X',                   'Consolas',       '7501000000103', 12499.00,  18),
  ('Nintendo Switch Lite',            'Consolas',       '7501000000104',  4999.00,  60),
  -- Videojuegos
  ('Mario Kart World',                'Videojuegos',    '7501000000201',  1599.00,  80),
  ('EA Sports FC 26',                 'Videojuegos',    '7501000000202',  1399.00, 120),
  ('Zelda: Tears of the Kingdom',     'Videojuegos',    '7501000000203',  1299.00,  65),
  ('Minecraft',                       'Videojuegos',    '7501000000204',   499.00, 200),
  ('Hollow Knight: Silksong',         'Videojuegos',    '7501000000205',   449.00,  45),
  ('Marvel''s Spider-Man 2',          'Videojuegos',    '7501000000206',  1199.00,  55),
  ('Grand Theft Auto VI',             'Videojuegos',    '7501000000207',  1699.00,  25),
  -- Accesorios
  ('Control DualSense',               'Accesorios',     '7501000000301',  1599.00,  90),
  ('Control Pro Nintendo Switch 2',   'Accesorios',     '7501000000302',  1799.00,  35),
  ('Audífonos gamer inalámbricos',    'Accesorios',     '7501000000303',  1299.00,  70),
  ('Tarjeta microSD 256 GB',          'Accesorios',     '7501000000304',   599.00, 150),
  -- Coleccionables
  ('Figura amiibo Link',              'Coleccionables', '7501000000401',   399.00,  30),
  ('Funko Pop Kratos',                'Coleccionables', '7501000000402',   349.00,  48)
) AS p(nombre, categoria, codigo, precio, stock)
JOIN categorias c ON c.descripcion = p.categoria AND c.estado = true;

COMMIT;

-- 4) Revisar
SELECT p.id_producto, p.nombre, c.descripcion AS categoria, p.precio_venta, p.cantidad_stock
FROM productos p JOIN categorias c ON c.id_categoria = p.id_categoria
WHERE p.estado = true
ORDER BY c.descripcion, p.nombre;

-- Los productos anteriores siguen en la tabla con estado = false (no se borraron).

-- =====================================================================
-- SOLO si ya habías ejecutado este archivo antes de agregar GTA VI:
-- =====================================================================
-- INSERT INTO productos (nombre, id_categoria, codigo_barras, precio_venta, cantidad_stock, estado, image_url)
-- SELECT 'Grand Theft Auto VI', id_categoria, '7501000000207', 1699.00, 25, true, NULL
-- FROM categorias WHERE descripcion = 'Videojuegos' AND estado = true;
