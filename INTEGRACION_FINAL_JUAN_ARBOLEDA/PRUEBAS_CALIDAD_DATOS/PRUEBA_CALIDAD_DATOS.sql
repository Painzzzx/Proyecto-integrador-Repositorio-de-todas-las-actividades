USE jardineria_dm;

-- =====================================================================
-- 1. VOLUMETRÍA (Conteo general de registros por tabla)
-- =====================================================================
SELECT 'dim_tiempo'   AS tabla, COUNT(*) AS total_registros FROM dim_tiempo
UNION ALL
SELECT 'dim_oficina',  COUNT(*) FROM dim_oficina
UNION ALL
SELECT 'dim_empleado', COUNT(*) FROM dim_empleado
UNION ALL
SELECT 'dim_cliente',  COUNT(*) FROM dim_cliente
UNION ALL
SELECT 'dim_producto', COUNT(*) FROM dim_producto
UNION ALL
SELECT 'fact_ventas',  COUNT(*) FROM fact_ventas
UNION ALL
SELECT 'fact_pagos',   COUNT(*) FROM fact_pagos;


-- =====================================================================
-- 2. COMPLETITUD (Valores nulos en claves y métricas)
-- =====================================================================
-- Nulos en fact_ventas
SELECT 
    COUNT(*) AS total_filas,
    SUM(CASE WHEN sk_tiempo_pedido  IS NULL THEN 1 ELSE 0 END) AS nulos_tiempo_pedido,
    SUM(CASE WHEN sk_tiempo_entrega IS NULL THEN 1 ELSE 0 END) AS nulos_tiempo_entrega,
    SUM(CASE WHEN sk_cliente        IS NULL THEN 1 ELSE 0 END) AS nulos_cliente,
    SUM(CASE WHEN sk_producto       IS NULL THEN 1 ELSE 0 END) AS nulos_producto,
    SUM(CASE WHEN sk_empleado       IS NULL THEN 1 ELSE 0 END) AS nulos_empleado,
    SUM(CASE WHEN sk_oficina        IS NULL THEN 1 ELSE 0 END) AS nulos_oficina,
    SUM(CASE WHEN cantidad          IS NULL THEN 1 ELSE 0 END) AS nulos_cantidad,
    SUM(CASE WHEN total_venta       IS NULL THEN 1 ELSE 0 END) AS nulos_total_venta
FROM fact_ventas;

-- Nulos en fact_pagos
SELECT 
    COUNT(*) AS total_filas,
    SUM(CASE WHEN sk_tiempo_pago IS NULL THEN 1 ELSE 0 END) AS nulos_tiempo_pago,
    SUM(CASE WHEN sk_cliente     IS NULL THEN 1 ELSE 0 END) AS nulos_cliente,
    SUM(CASE WHEN sk_empleado    IS NULL THEN 1 ELSE 0 END) AS nulos_empleado,
    SUM(CASE WHEN sk_oficina     IS NULL THEN 1 ELSE 0 END) AS nulos_oficina,
    SUM(CASE WHEN id_transaccion IS NULL THEN 1 ELSE 0 END) AS nulos_transaccion,
    SUM(CASE WHEN forma_pago     IS NULL THEN 1 ELSE 0 END) AS nulos_forma_pago,
    SUM(CASE WHEN total_pagado   IS NULL THEN 1 ELSE 0 END) AS nulos_total_pagado
FROM fact_pagos;


-- =====================================================================
-- 3. UNICIDAD (Detección de duplicados en claves de negocio)
-- =====================================================================
SELECT 'dim_cliente (id_cliente_origen)' AS prueba, COUNT(*) AS duplicados
FROM (SELECT id_cliente_origen FROM dim_cliente GROUP BY id_cliente_origen HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'dim_cliente (nombre_cliente)', COUNT(*)
FROM (SELECT nombre_cliente FROM dim_cliente GROUP BY nombre_cliente HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'dim_producto (codigo_producto)', COUNT(*)
FROM (SELECT codigo_producto FROM dim_producto GROUP BY codigo_producto HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'dim_empleado (id_empleado_origen)', COUNT(*)
FROM (SELECT id_empleado_origen FROM dim_empleado GROUP BY id_empleado_origen HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'dim_oficina (codigo_oficina)', COUNT(*)
FROM (SELECT codigo_oficina FROM dim_oficina GROUP BY codigo_oficina HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'dim_tiempo (fecha)', COUNT(*)
FROM (SELECT fecha FROM dim_tiempo GROUP BY fecha HAVING COUNT(*) > 1) t
UNION ALL
SELECT 'fact_pagos (id_transaccion)', COUNT(*)
FROM (SELECT id_transaccion FROM fact_pagos GROUP BY id_transaccion HAVING COUNT(*) > 1) t;


-- =====================================================================
-- 4. INTEGRIDAD REFERENCIAL (Registros huérfanos en tablas de hechos)
-- =====================================================================
SELECT 'fact_ventas -> dim_cliente' AS relacion, COUNT(*) AS huerfanos
FROM fact_ventas f LEFT JOIN dim_cliente d ON f.sk_cliente = d.sk_cliente
WHERE d.sk_cliente IS NULL
UNION ALL
SELECT 'fact_ventas -> dim_producto', COUNT(*)
FROM fact_ventas f LEFT JOIN dim_producto d ON f.sk_producto = d.sk_producto
WHERE d.sk_producto IS NULL
UNION ALL
SELECT 'fact_ventas -> dim_empleado', COUNT(*)
FROM fact_ventas f LEFT JOIN dim_empleado d ON f.sk_empleado = d.sk_empleado
WHERE f.sk_empleado IS NOT NULL AND d.sk_empleado IS NULL
UNION ALL
SELECT 'fact_ventas -> dim_oficina', COUNT(*)
FROM fact_ventas f LEFT JOIN dim_oficina d ON f.sk_oficina = d.sk_oficina
WHERE f.sk_oficina IS NOT NULL AND d.sk_oficina IS NULL
UNION ALL
SELECT 'fact_ventas -> dim_tiempo (pedido)', COUNT(*)
FROM fact_ventas f LEFT JOIN dim_tiempo d ON f.sk_tiempo_pedido = d.sk_tiempo
WHERE d.sk_tiempo IS NULL
UNION ALL
SELECT 'fact_ventas -> dim_tiempo (entrega)', COUNT(*)
FROM fact_ventas f LEFT JOIN dim_tiempo d ON f.sk_tiempo_entrega = d.sk_tiempo
WHERE f.sk_tiempo_entrega IS NOT NULL AND d.sk_tiempo IS NULL
UNION ALL
SELECT 'fact_pagos -> dim_cliente', COUNT(*)
FROM fact_pagos f LEFT JOIN dim_cliente d ON f.sk_cliente = d.sk_cliente
WHERE d.sk_cliente IS NULL
UNION ALL
SELECT 'fact_pagos -> dim_empleado', COUNT(*)
FROM fact_pagos f LEFT JOIN dim_empleado d ON f.sk_empleado = d.sk_empleado
WHERE f.sk_empleado IS NOT NULL AND d.sk_empleado IS NULL
UNION ALL
SELECT 'fact_pagos -> dim_oficina', COUNT(*)
FROM fact_pagos f LEFT JOIN dim_oficina d ON f.sk_oficina = d.sk_oficina
WHERE f.sk_oficina IS NOT NULL AND d.sk_oficina IS NULL
UNION ALL
SELECT 'fact_pagos -> dim_tiempo (pago)', COUNT(*)
FROM fact_pagos f LEFT JOIN dim_tiempo d ON f.sk_tiempo_pago = d.sk_tiempo
WHERE d.sk_tiempo IS NULL;


-- =====================================================================
-- 5. CONSISTENCIA Y REGLAS DE NEGOCIO (Resumen en una sola tabla)
-- =====================================================================
SELECT 'Ventas inválidas (<=0)' AS prueba, COUNT(*) AS hallazgos
FROM fact_ventas
WHERE cantidad <= 0 OR precio_unidad <= 0 OR total_venta < 0 OR total_costo < 0
UNION ALL
SELECT 'Errores cálculo total_venta', COUNT(*)
FROM fact_ventas
WHERE ABS(total_venta - (cantidad * precio_unidad)) > 0.01
UNION ALL
SELECT 'Errores cálculo total_costo', COUNT(*)
FROM fact_ventas
WHERE ABS(total_costo - (cantidad * costo_unidad)) > 0.01
UNION ALL
SELECT 'Errores cálculo margen_ganancia', COUNT(*)
FROM fact_ventas
WHERE ABS(margen_ganancia - (total_venta - total_costo)) > 0.01
UNION ALL
SELECT 'Pagos inválidos (<=0)', COUNT(*)
FROM fact_pagos
WHERE total_pagado <= 0
UNION ALL
SELECT 'Productos con precio anómalo', COUNT(*)
FROM dim_producto
WHERE precio_proveedor <= 0 OR precio_venta_catalogo <= 0 OR precio_proveedor > precio_venta_catalogo
UNION ALL
SELECT 'Clientes con crédito inválido (<=0)', COUNT(*)
FROM dim_cliente
WHERE limite_credito <= 0;