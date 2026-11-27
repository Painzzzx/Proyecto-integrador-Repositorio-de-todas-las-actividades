USE jardineria_dm;

-- 1. IDENTIFICACIÓN DEL PRODUCTO MÁS VENDIDO 
SELECT 
    dp.codigo_producto AS Codigo,
    dp.nombre_producto AS Producto,
    dp.categoria AS Categoria,
    SUM(fv.cantidad) AS Total_Unidades_Vendidas,
    SUM(fv.total_venta) AS Ingresos_Totales,
    SUM(fv.margen_ganancia) AS Margen_Ganancia
FROM fact_ventas fv
INNER JOIN dim_producto dp ON fv.sk_producto = dp.sk_producto
WHERE fv.estado_pedido = 'Entregado'
GROUP BY dp.codigo_producto, dp.nombre_producto, dp.categoria
ORDER BY Total_Unidades_Vendidas DESC
LIMIT 10;

-- 2. ANÁLISIS DE VENTAS Y RENTABILIDAD POR CATEGORÍA
SELECT 
    dp.categoria AS Categoria,
    COUNT(DISTINCT fv.id_pedido_origen) AS Cantidad_Pedidos,
    SUM(fv.cantidad) AS Unidades_Vendidas,
    SUM(fv.total_venta) AS Ingresos_Totales,
    SUM(fv.total_costo) AS Costo_Total,
    SUM(fv.margen_ganancia) AS Margen_Neto
FROM fact_ventas fv
INNER JOIN dim_producto dp ON fv.sk_producto = dp.sk_producto
WHERE fv.estado_pedido = 'Entregado'
GROUP BY dp.categoria
ORDER BY Ingresos_Totales DESC;

-- 3. TOP 5 MEJORES CLIENTES POR VOLUMEN DE COMPRA
SELECT 
    dc.nombre_cliente AS Cliente,
    dc.pais AS Pais,
    dc.ciudad AS Ciudad,
    COUNT(DISTINCT fv.id_pedido_origen) AS Total_Pedidos,
    SUM(fv.total_venta) AS Total_Comprado
FROM fact_ventas fv
INNER JOIN dim_cliente dc ON fv.sk_cliente = dc.sk_cliente
WHERE fv.estado_pedido = 'Entregado'
GROUP BY dc.nombre_cliente, dc.pais, dc.ciudad
ORDER BY Total_Comprado DESC
LIMIT 5;

-- 4. EVOLUCIÓN DE VENTAS POR AÑO Y TRIMESTRE
SELECT 
    dt.anio AS Anio,
    dt.trimestre AS Trimestre,
    SUM(fv.cantidad) AS Unidades_Vendidas,
    SUM(fv.total_venta) AS Ingresos_Totales,
    SUM(fv.margen_ganancia) AS Margen_Ganancia
FROM fact_ventas fv
INNER JOIN dim_tiempo dt ON fv.sk_tiempo_pedido = dt.sk_tiempo
WHERE fv.estado_pedido = 'Entregado'
GROUP BY dt.anio, dt.trimestre
ORDER BY dt.anio, dt.trimestre;

-- 5. RENDIMIENTO COMERCIAL POR OFICINA Y PAÍS
SELECT 
    dof.codigo_oficina AS Oficina,
    dof.ciudad AS Ciudad_Oficina,
    dof.pais AS Pais_Oficina,
    SUM(fv.total_venta) AS Ventas_Generadas,
    SUM(fv.margen_ganancia) AS Margen_Generado
FROM fact_ventas fv
INNER JOIN dim_oficina dof ON fv.sk_oficina = dof.sk_oficina
WHERE fv.estado_pedido = 'Entregado'
GROUP BY dof.codigo_oficina, dof.ciudad, dof.pais
ORDER BY Ventas_Generadas DESC;