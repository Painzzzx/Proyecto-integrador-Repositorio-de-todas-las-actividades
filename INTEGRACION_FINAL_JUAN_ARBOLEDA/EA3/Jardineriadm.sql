
DROP DATABASE IF EXISTS jardineria_dm;
CREATE DATABASE jardineria_dm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE jardineria_dm;


-- 1. CREACIÓN DE TABLAS DE DIMENSIONES (Con Llaves Subrogadas)


CREATE TABLE dim_tiempo (
  sk_tiempo INT AUTO_INCREMENT PRIMARY KEY,
  fecha DATE NOT NULL UNIQUE,
  anio SMALLINT NOT NULL,
  trimestre TINYINT NOT NULL,
  mes TINYINT NOT NULL,
  nombre_mes VARCHAR(15) NOT NULL,
  dia TINYINT NOT NULL,
  dia_semana VARCHAR(15) NOT NULL
);

CREATE TABLE dim_oficina (
  sk_oficina INT AUTO_INCREMENT PRIMARY KEY,
  id_oficina_origen INT NOT NULL,
  codigo_oficina VARCHAR(10),
  ciudad VARCHAR(30),
  region VARCHAR(50),
  pais VARCHAR(50),
  codigo_postal VARCHAR(10)
);

CREATE TABLE dim_empleado (
  sk_empleado INT AUTO_INCREMENT PRIMARY KEY,
  id_empleado_origen INT NOT NULL,
  nombre_completo VARCHAR(150),
  puesto VARCHAR(50),
  email VARCHAR(100),
  id_oficina_origen INT
);

CREATE TABLE dim_cliente (
  sk_cliente INT AUTO_INCREMENT PRIMARY KEY,
  id_cliente_origen INT NOT NULL,
  nombre_cliente VARCHAR(50),
  nombre_contacto_completo VARCHAR(70),
  ciudad VARCHAR(50),
  region VARCHAR(50),
  pais VARCHAR(50),
  codigo_postal VARCHAR(10),
  limite_credito NUMERIC(15,2)
);

CREATE TABLE dim_producto (
  sk_producto INT AUTO_INCREMENT PRIMARY KEY,
  id_producto_origen INT NOT NULL,
  codigo_producto VARCHAR(15),
  nombre_producto VARCHAR(70),
  categoria VARCHAR(50),
  proveedor VARCHAR(50),
  dimensiones VARCHAR(25),
  precio_venta_catalogo NUMERIC(15,2),
  precio_proveedor NUMERIC(15,2)
);


-- 2. CREACIÓN DE TABLAS DE HECHOS


CREATE TABLE fact_ventas (
  sk_venta INT AUTO_INCREMENT PRIMARY KEY,
  id_detalle_pedido_origen INT NOT NULL,
  id_pedido_origen INT NOT NULL,
  sk_tiempo_pedido INT NOT NULL,
  sk_tiempo_entrega INT NULL,
  sk_cliente INT NOT NULL,
  sk_producto INT NOT NULL,
  sk_empleado INT NULL,
  sk_oficina INT NULL,
  estado_pedido VARCHAR(15),
  cantidad INT NOT NULL,
  precio_unidad NUMERIC(15,2) NOT NULL,
  costo_unidad NUMERIC(15,2) NOT NULL,
  total_venta NUMERIC(15,2) NOT NULL,
  total_costo NUMERIC(15,2) NOT NULL,
  margen_ganancia NUMERIC(15,2) NOT NULL,
  FOREIGN KEY (sk_tiempo_pedido) REFERENCES dim_tiempo(sk_tiempo),
  FOREIGN KEY (sk_tiempo_entrega) REFERENCES dim_tiempo(sk_tiempo),
  FOREIGN KEY (sk_cliente) REFERENCES dim_cliente(sk_cliente),
  FOREIGN KEY (sk_producto) REFERENCES dim_producto(sk_producto),
  FOREIGN KEY (sk_empleado) REFERENCES dim_empleado(sk_empleado),
  FOREIGN KEY (sk_oficina) REFERENCES dim_oficina(sk_oficina)
);

CREATE TABLE fact_pagos (
  sk_pago INT AUTO_INCREMENT PRIMARY KEY,
  id_pago_origen INT NOT NULL,
  id_transaccion VARCHAR(50),
  sk_tiempo_pago INT NOT NULL,
  sk_cliente INT NOT NULL,
  sk_empleado INT NULL,
  sk_oficina INT NULL,
  forma_pago VARCHAR(40),
  total_pagado NUMERIC(15,2) NOT NULL,
  FOREIGN KEY (sk_tiempo_pago) REFERENCES dim_tiempo(sk_tiempo),
  FOREIGN KEY (sk_cliente) REFERENCES dim_cliente(sk_cliente),
  FOREIGN KEY (sk_empleado) REFERENCES dim_empleado(sk_empleado),
  FOREIGN KEY (sk_oficina) REFERENCES dim_oficina(sk_oficina)
);


-- 3. LIMPIEZA PREVIA 

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE fact_ventas;
TRUNCATE TABLE fact_pagos;
TRUNCATE TABLE dim_tiempo;
TRUNCATE TABLE dim_oficina;
TRUNCATE TABLE dim_empleado;
TRUNCATE TABLE dim_cliente;
TRUNCATE TABLE dim_producto;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO dim_tiempo (fecha, anio, trimestre, mes, nombre_mes, dia, dia_semana)
SELECT DISTINCT
  f.fecha,
  YEAR(f.fecha),
  QUARTER(f.fecha),
  MONTH(f.fecha),
  CASE MONTH(f.fecha)
    WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
    WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
    WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Septiembre'
    WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
  END,
  DAY(f.fecha),
  CASE DAYOFWEEK(f.fecha)
    WHEN 1 THEN 'Domingo' WHEN 2 THEN 'Lunes' WHEN 3 THEN 'Martes'
    WHEN 4 THEN 'Miércoles' WHEN 5 THEN 'Jueves' WHEN 6 THEN 'Viernes'
    WHEN 7 THEN 'Sábado'
  END
FROM (
  SELECT fecha_pedido AS fecha FROM jardineria_staging.stg_pedido WHERE fecha_pedido IS NOT NULL
  UNION
  SELECT fecha_entrega AS fecha FROM jardineria_staging.stg_pedido WHERE fecha_entrega IS NOT NULL
  UNION
  SELECT fecha_pago AS fecha FROM jardineria_staging.stg_pago WHERE fecha_pago IS NOT NULL
) AS f
ORDER BY f.fecha;

INSERT INTO dim_oficina (id_oficina_origen, codigo_oficina, ciudad, region, pais, codigo_postal)
SELECT ID_oficina, Descripcion, ciudad, COALESCE(region, 'Sin Región'), pais, codigo_postal
FROM jardineria_staging.stg_oficina;

INSERT INTO dim_empleado (id_empleado_origen, nombre_completo, puesto, email, id_oficina_origen)
SELECT ID_empleado, CONCAT_WS(' ', nombre, apellido1, apellido2), puesto, email, ID_oficina
FROM jardineria_staging.stg_empleado;

INSERT INTO dim_cliente (
  id_cliente_origen, nombre_cliente, nombre_contacto_completo, ciudad, region, pais, codigo_postal, limite_credito
)
SELECT 
  ID_cliente, nombre_cliente, CONCAT_WS(' ', nombre_contacto, apellido_contacto),
  ciudad, COALESCE(region, 'Sin Región'), pais, COALESCE(codigo_postal, 'N/A'), limite_credito
FROM jardineria_staging.stg_cliente;

INSERT INTO dim_producto (
  id_producto_origen, codigo_producto, nombre_producto, categoria, proveedor, dimensiones, precio_venta_catalogo, precio_proveedor
)
SELECT 
  p.ID_producto, p.CodigoProducto, p.nombre, COALESCE(c.Desc_Categoria, 'Sin Categoría'),
  COALESCE(p.proveedor, 'Sin Proveedor'), COALESCE(p.dimensiones, 'N/A'), p.precio_venta, COALESCE(p.precio_proveedor, 0)
FROM jardineria_staging.stg_producto p
LEFT JOIN jardineria_staging.stg_categoria_producto c ON p.Categoria = c.Id_Categoria;

INSERT INTO fact_ventas (
  id_detalle_pedido_origen, id_pedido_origen, sk_tiempo_pedido, sk_tiempo_entrega,
  sk_cliente, sk_producto, sk_empleado, sk_oficina, estado_pedido,
  cantidad, precio_unidad, costo_unidad, total_venta, total_costo, margen_ganancia
)
SELECT 
  dp.ID_detalle_pedido, dp.ID_pedido, tp.sk_tiempo, te.sk_tiempo,
  dc.sk_cliente, dpr.sk_producto, de.sk_empleado, dof.sk_oficina, ped.estado,
  dp.cantidad, dp.precio_unidad, COALESCE(prod.precio_proveedor, 0),
  (dp.cantidad * dp.precio_unidad),
  (dp.cantidad * COALESCE(prod.precio_proveedor, 0)),
  (dp.cantidad * (dp.precio_unidad - COALESCE(prod.precio_proveedor, 0)))
FROM jardineria_staging.stg_detalle_pedido dp
INNER JOIN jardineria_staging.stg_pedido ped ON dp.ID_pedido = ped.ID_pedido
INNER JOIN jardineria_staging.stg_cliente cli ON ped.ID_cliente = cli.ID_cliente
INNER JOIN jardineria_staging.stg_producto prod ON dp.ID_producto = prod.ID_producto
INNER JOIN dim_tiempo tp ON ped.fecha_pedido = tp.fecha
LEFT JOIN dim_tiempo te ON ped.fecha_entrega = te.fecha
INNER JOIN dim_cliente dc ON cli.ID_cliente = dc.id_cliente_origen
INNER JOIN dim_producto dpr ON prod.ID_producto = dpr.id_producto_origen
LEFT JOIN dim_empleado de ON cli.ID_empleado_rep_ventas = de.id_empleado_origen
LEFT JOIN dim_oficina dof ON de.id_oficina_origen = dof.id_oficina_origen;

INSERT INTO fact_pagos (
  id_pago_origen, id_transaccion, sk_tiempo_pago, sk_cliente, sk_empleado, sk_oficina, forma_pago, total_pagado
)
SELECT 
  pg.ID_pago, pg.id_transaccion, tp.sk_tiempo, dc.sk_cliente, de.sk_empleado, dof.sk_oficina, pg.forma_pago, pg.total
FROM jardineria_staging.stg_pago pg
INNER JOIN jardineria_staging.stg_cliente cli ON pg.ID_cliente = cli.ID_cliente
INNER JOIN dim_tiempo tp ON pg.fecha_pago = tp.fecha
INNER JOIN dim_cliente dc ON cli.ID_cliente = dc.id_cliente_origen
LEFT JOIN dim_empleado de ON cli.ID_empleado_rep_ventas = de.id_empleado_origen
LEFT JOIN dim_oficina dof ON de.id_oficina_origen = dof.id_oficina_origen;


-- 4. VALIDACIÓN DE CONTEO EN DATA MART 

SELECT 'dim_tiempo' AS Tabla, COUNT(*) AS Registros FROM dim_tiempo
UNION ALL
SELECT 'dim_oficina', COUNT(*) FROM dim_oficina
UNION ALL
SELECT 'dim_empleado', COUNT(*) FROM dim_empleado
UNION ALL
SELECT 'dim_cliente', COUNT(*) FROM dim_cliente
UNION ALL
SELECT 'dim_producto', COUNT(*) FROM dim_producto
UNION ALL
SELECT 'fact_ventas', COUNT(*) FROM fact_ventas
UNION ALL
SELECT 'fact_pagos', COUNT(*) FROM fact_pagos;
