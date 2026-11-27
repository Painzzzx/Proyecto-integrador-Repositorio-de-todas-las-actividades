
DROP DATABASE IF EXISTS jardineria_staging;
CREATE DATABASE jardineria_staging CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE jardineria_staging;


-- 1. CREACIÓN DE TABLAS STAGING 
-
CREATE TABLE stg_oficina (
  ID_oficina INT PRIMARY KEY,
  Descripcion VARCHAR(10),
  ciudad VARCHAR(30),
  pais VARCHAR(50),
  region VARCHAR(50),
  codigo_postal VARCHAR(10),
  telefono VARCHAR(20),
  linea_direccion1 VARCHAR(50),
  linea_direccion2 VARCHAR(50),
  fecha_carga DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_empleado (
  ID_empleado INT PRIMARY KEY,
  nombre VARCHAR(50),
  apellido1 VARCHAR(50),
  apellido2 VARCHAR(50),
  extension VARCHAR(10),
  email VARCHAR(100),
  ID_oficina INT,
  ID_jefe INT,
  puesto VARCHAR(50),
  fecha_carga DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_categoria_producto (
  Id_Categoria INT PRIMARY KEY,
  Desc_Categoria VARCHAR(50),
  descripcion_texto TEXT,
  fecha_carga DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_cliente (
  ID_cliente INT PRIMARY KEY,
  nombre_cliente VARCHAR(50),
  nombre_contacto VARCHAR(30),
  apellido_contacto VARCHAR(30),
  telefono VARCHAR(15),
  fax VARCHAR(15),
  linea_direccion1 VARCHAR(50),
  linea_direccion2 VARCHAR(50),
  ciudad VARCHAR(50),
  region VARCHAR(50),
  pais VARCHAR(50),
  codigo_postal VARCHAR(10),
  ID_empleado_rep_ventas INT,
  limite_credito NUMERIC(15,2),
  fecha_carga DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_pedido (
  ID_pedido INT PRIMARY KEY,
  fecha_pedido DATE,
  fecha_esperada DATE,
  fecha_entrega DATE,
  estado VARCHAR(15),
  comentarios TEXT,
  ID_cliente INT,
  fecha_carga DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_producto (
  ID_producto INT PRIMARY KEY,
  CodigoProducto VARCHAR(15),
  nombre VARCHAR(70),
  Categoria INT,
  dimensiones VARCHAR(25),
  proveedor VARCHAR(50),
  descripcion TEXT,
  cantidad_en_stock SMALLINT,
  precio_venta NUMERIC(15,2),
  precio_proveedor NUMERIC(15,2),
  fecha_carga DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_detalle_pedido (
  ID_detalle_pedido INT PRIMARY KEY,
  ID_pedido INT,
  ID_producto INT,
  cantidad INTEGER,
  precio_unidad NUMERIC(15,2),
  numero_linea SMALLINT,
  fecha_carga DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_pago (
  ID_pago INT PRIMARY KEY,
  ID_cliente INT,
  forma_pago VARCHAR(40),
  id_transaccion VARCHAR(50),
  fecha_pago DATE,
  total NUMERIC(15,2),
  fecha_carga DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- 2. LIMPIEZA PREVIA 

TRUNCATE TABLE stg_oficina;
INSERT INTO jardineria_staging.stg_oficina (
  ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, telefono, linea_direccion1, linea_direccion2
)
SELECT 
  ID_oficina,
  TRIM(Descripcion),
  TRIM(ciudad),
  CASE 
    WHEN TRIM(pais) IN ('Spain', 'España') THEN 'España'
    WHEN TRIM(pais) IN ('USA', 'EEUU') THEN 'Estados Unidos'
    WHEN TRIM(pais) IN ('England', 'Inglaterra', 'United Kingdom') THEN 'Reino Unido'
    ELSE TRIM(pais)
  END AS pais,
  NULLIF(TRIM(region), ''),
  TRIM(codigo_postal),
  TRIM(telefono),
  TRIM(linea_direccion1),
  NULLIF(TRIM(linea_direccion2), '')
FROM jardineria.oficina;

TRUNCATE TABLE stg_empleado;
INSERT INTO jardineria_staging.stg_empleado (
  ID_empleado, nombre, apellido1, apellido2, extension, email, ID_oficina, ID_jefe, puesto
)
SELECT 
  ID_empleado,
  TRIM(nombre),
  TRIM(apellido1),
  NULLIF(TRIM(apellido2), ''),
  TRIM(extension),
  LOWER(TRIM(email)),
  ID_oficina,
  ID_jefe,
  TRIM(puesto)
FROM jardineria.empleado;

TRUNCATE TABLE stg_categoria_producto;
INSERT INTO jardineria_staging.stg_categoria_producto (
  Id_Categoria, Desc_Categoria, descripcion_texto
)
SELECT 
  Id_Categoria,
  TRIM(Desc_Categoria),
  NULLIF(TRIM(descripcion_texto), '')
FROM jardineria.Categoria_producto;

TRUNCATE TABLE stg_cliente;
INSERT INTO jardineria_staging.stg_cliente (
  ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, telefono, fax,
  linea_direccion1, linea_direccion2, ciudad, region, pais, codigo_postal,
  ID_empleado_rep_ventas, limite_credito
)
SELECT 
  ID_cliente,
  TRIM(nombre_cliente),
  REPLACE(TRIM(nombre_contacto), 'FraÃ§ois', 'François'),
  TRIM(apellido_contacto),
  TRIM(telefono),
  TRIM(fax),
  REPLACE(TRIM(linea_direccion1), '15Ã¨me', '15ème'),
  NULLIF(TRIM(linea_direccion2), ''),
  TRIM(ciudad),
  NULLIF(TRIM(region), ''),
  CASE 
    WHEN TRIM(pais) IN ('Spain', 'España') THEN 'España'
    WHEN TRIM(pais) IN ('USA', 'EEUU') THEN 'Estados Unidos'
    WHEN TRIM(pais) IN ('England', 'Inglaterra', 'United Kingdom') THEN 'Reino Unido'
    WHEN TRIM(pais) = 'France' THEN 'Francia'
    ELSE TRIM(pais)
  END AS pais,
  NULLIF(TRIM(codigo_postal), ''),
  ID_empleado_rep_ventas,
  limite_credito
FROM jardineria.cliente;

TRUNCATE TABLE stg_pedido;
INSERT INTO jardineria_staging.stg_pedido (
  ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, comentarios, ID_cliente
)
SELECT 
  ID_pedido,
  fecha_pedido,
  fecha_esperada,
  fecha_entrega,
  TRIM(estado),
  NULLIF(TRIM(comentarios), ''),
  ID_cliente
FROM jardineria.pedido;

TRUNCATE TABLE stg_producto;
INSERT INTO jardineria_staging.stg_producto (
  ID_producto, CodigoProducto, nombre, Categoria, dimensiones, proveedor,
  descripcion, cantidad_en_stock, precio_venta, precio_proveedor
)
SELECT 
  ID_producto,
  TRIM(CodigoProducto),
  REPLACE(REPLACE(TRIM(nombre), '1Âª', '1ª'), 'DECÃ“', 'DECÓ'),
  Categoria,
  NULLIF(TRIM(dimensiones), ''),
  NULLIF(TRIM(proveedor), ''),
  NULLIF(REPLACE(REPLACE(TRIM(descripcion), 'diÃ metro', 'diámetro'), 'Â‘corazónÂ’', '‘corazón’'), ''),
  cantidad_en_stock,
  precio_venta,
  precio_proveedor
FROM jardineria.producto;

TRUNCATE TABLE stg_detalle_pedido;
INSERT INTO jardineria_staging.stg_detalle_pedido (
  ID_detalle_pedido, ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea
)
SELECT 
  ID_detalle_pedido,
  ID_pedido,
  ID_producto,
  cantidad,
  precio_unidad,
  numero_linea
FROM jardineria.detalle_pedido;

TRUNCATE TABLE stg_pago;
INSERT INTO jardineria_staging.stg_pago (
  ID_pago, ID_cliente, forma_pago, id_transaccion, fecha_pago, total
)
SELECT 
  ID_pago,
  ID_cliente,
  TRIM(forma_pago),
  TRIM(id_transaccion),
  fecha_pago,
  total
FROM jardineria.pago;


-- 3. VALIDACIÓN COMPLETA DE CONTEO DE REGISTROS 

SELECT 'oficina' AS Tabla, (SELECT COUNT(*) FROM jardineria.oficina) AS Origen, (SELECT COUNT(*) FROM jardineria_staging.stg_oficina) AS Staging
UNION ALL
SELECT 'empleado', (SELECT COUNT(*) FROM jardineria.empleado), (SELECT COUNT(*) FROM jardineria_staging.stg_empleado)
UNION ALL
SELECT 'categoria_producto', (SELECT COUNT(*) FROM jardineria.Categoria_producto), (SELECT COUNT(*) FROM jardineria_staging.stg_categoria_producto)
UNION ALL
SELECT 'cliente', (SELECT COUNT(*) FROM jardineria.cliente), (SELECT COUNT(*) FROM jardineria_staging.stg_cliente)
UNION ALL
SELECT 'pedido', (SELECT COUNT(*) FROM jardineria.pedido), (SELECT COUNT(*) FROM jardineria_staging.stg_pedido)
UNION ALL
SELECT 'producto', (SELECT COUNT(*) FROM jardineria.producto), (SELECT COUNT(*) FROM jardineria_staging.stg_producto)
UNION ALL
SELECT 'detalle_pedido', (SELECT COUNT(*) FROM jardineria.detalle_pedido), (SELECT COUNT(*) FROM jardineria_staging.stg_detalle_pedido)
UNION ALL
SELECT 'pago', (SELECT COUNT(*) FROM jardineria.pago), (SELECT COUNT(*) FROM jardineria_staging.stg_pago);