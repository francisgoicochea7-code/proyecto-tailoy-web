USE proyecto_tailoy;

-- ============================================================
-- BLOQUE V. Consultas utilizando GROUP BY (corregido)
-- ============================================================

-- 75. Resumen de importes por proveedor
WITH rec_linea AS (
    SELECT dr.detalle_orden_id, SUM(dr.cantidad) AS cant_recibida
    FROM detalle_recepcion dr
    GROUP BY dr.detalle_orden_id
)
SELECT p.nombre AS proveedor,
       SUM(CASE WHEN oc.estado IN ('EMITIDA','PARCIAL','RECIBIDA')
                THEN d.cantidad * d.costo_unitario ELSE 0 END) AS importe_ordenes,
       SUM(COALESCE(rl.cant_recibida, 0) * d.costo_unitario) AS importe_recibido,
       SUM(CASE WHEN oc.estado IN ('EMITIDA','PARCIAL','RECIBIDA')
                THEN d.cantidad * d.costo_unitario ELSE 0 END)
         - SUM(COALESCE(rl.cant_recibida, 0) * d.costo_unitario) AS importe_pendiente
FROM proveedor p
JOIN orden_compra oc ON oc.proveedor_id = p.proveedor_id
JOIN detalle_orden d ON d.orden_id = oc.orden_id
LEFT JOIN rec_linea rl ON rl.detalle_orden_id = d.detalle_orden_id
GROUP BY p.proveedor_id, p.nombre
ORDER BY p.nombre;

-- ============================================================
-- BLOQUE VI. Consultas utilizando HAVING
-- ============================================================

-- 76. Categorías con más de diez productos
SELECT c.nombre AS categoria, COUNT(pr.producto_id) AS cantidad_productos
FROM categoria c
JOIN producto pr ON pr.categoria_id = c.categoria_id
GROUP BY c.categoria_id, c.nombre
HAVING COUNT(pr.producto_id) > 10;

-- 77. Proveedores que ofrecen más de cinco productos
SELECT p.nombre AS proveedor, COUNT(DISTINCT pp.producto_id) AS cantidad_productos
FROM proveedor p
JOIN producto_proveedor pp ON pp.proveedor_id = p.proveedor_id
GROUP BY p.proveedor_id, p.nombre
HAVING COUNT(DISTINCT pp.producto_id) > 5;

-- 78. Proveedores con órdenes por más de S/ 5 000
SELECT p.nombre AS proveedor, SUM(d.cantidad * d.costo_unitario) AS importe_acumulado
FROM proveedor p
JOIN orden_compra oc ON oc.proveedor_id = p.proveedor_id
JOIN detalle_orden d ON d.orden_id = oc.orden_id
WHERE oc.estado IN ('EMITIDA','PARCIAL','RECIBIDA')
GROUP BY p.proveedor_id, p.nombre
HAVING SUM(d.cantidad * d.costo_unitario) > 5000;

-- 79. Productos con salidas acumuladas mayores a 100 unidades
SELECT pr.codigo, pr.nombre AS producto, u.nombre AS unidad_medida,
       SUM(ds.cantidad) AS cantidad_retirada
FROM detalle_salida ds
JOIN producto pr ON pr.producto_id = ds.producto_id
JOIN unidad u ON u.unidad_id = pr.unidad_id
GROUP BY pr.producto_id, pr.codigo, pr.nombre, u.nombre
HAVING SUM(ds.cantidad) > 100;

-- 80. Almacenes con más de cinco productos en nivel crítico
SELECT a.nombre AS almacen, COUNT(*) AS productos_criticos
FROM inventario i
JOIN almacen a ON a.almacen_id = i.almacen_id
WHERE i.stock <= i.stock_minimo
GROUP BY a.almacen_id, a.nombre
HAVING COUNT(*) > 5;

-- ============================================================
-- BLOQUE VII. Funciones de cadena
-- ============================================================

-- 81. Código y nombre concatenados
SELECT CONCAT(pr.codigo, ' - ', pr.nombre) AS descripcion_producto
FROM producto pr;

-- 82. Proveedor en mayúsculas y correo en minúsculas
SELECT UPPER(p.nombre) AS proveedor, LOWER(p.correo) AS correo
FROM proveedor p;

-- 83. Primeros y últimos tres caracteres del código
SELECT codigo, nombre, LEFT(codigo, 3) AS primeros_tres, RIGHT(codigo, 3) AS ultimos_tres
FROM producto;

-- 84. Longitud y primeros diez caracteres del nombre
SELECT nombre, CHAR_LENGTH(nombre) AS cantidad_caracteres, SUBSTRING(nombre, 1, 10) AS primeros_diez
FROM producto;

-- 85. Dominio del correo electrónico
SELECT nombre, correo, SUBSTRING_INDEX(correo, '@', -1) AS dominio
FROM usuario;

-- 86. Nombre de producto normalizado
SELECT nombre AS nombre_original, REPLACE(UPPER(TRIM(nombre)), ' ', '_') AS nombre_normalizado
FROM producto;

-- 87. Código de orden con ocho dígitos
SELECT orden_id, CONCAT('OC-', LPAD(orden_id, 8, '0')) AS codigo_orden
FROM orden_compra;

-- ============================================================
-- BLOQUE VIII. Funciones lógicas y condicionales
-- ============================================================

-- 88. Estado del producto con IF()
SELECT codigo, nombre, IF(activo = 1, 'ACTIVO', 'INACTIVO') AS estado
FROM producto;

-- 89. Clasificación del inventario
SELECT a.nombre AS almacen, pr.codigo, pr.nombre AS producto,
       i.stock, i.stock_minimo, i.stock_objetivo,
       CASE WHEN i.stock = 0 THEN 'SIN STOCK'
            WHEN i.stock <= i.stock_minimo THEN 'STOCK CRÍTICO'
            WHEN i.stock < i.stock_objetivo THEN 'STOCK DISPONIBLE'
            ELSE 'STOCK OBJETIVO ALCANZADO' END AS situacion
FROM inventario i
JOIN almacen a ON a.almacen_id = i.almacen_id
JOIN producto pr ON pr.producto_id = i.producto_id;

-- 90. Datos de contacto con nulos reemplazados
SELECT documento, nombre,
       IFNULL(telefono, 'NO REGISTRADO') AS telefono,
       IFNULL(correo, 'NO REGISTRADO') AS correo
FROM proveedor;

-- 91. Cantidad sugerida de reposición
SELECT pr.codigo, a.nombre AS almacen, i.stock, i.stock_minimo, i.stock_objetivo,
       CASE WHEN i.stock <= i.stock_minimo
            THEN GREATEST(i.stock_objetivo - i.stock, 0) ELSE 0 END AS cantidad_sugerida
FROM inventario i
JOIN producto pr ON pr.producto_id = i.producto_id
JOIN almacen a ON a.almacen_id = i.almacen_id;

-- 92. Descripción del estado de la orden
SELECT oc.orden_id, p.nombre AS proveedor, oc.estado AS estado_original,
       CASE oc.estado
            WHEN 'BORRADOR' THEN 'PENDIENTE DE EMISIÓN'
            WHEN 'EMITIDA' THEN 'PENDIENTE DE RECEPCIÓN'
            WHEN 'PARCIAL' THEN 'RECEPCIÓN INCOMPLETA'
            WHEN 'RECIBIDA' THEN 'RECEPCIÓN COMPLETA'
            ELSE 'ESTADO NO DEFINIDO' END AS descripcion_estado
FROM orden_compra oc
JOIN proveedor p ON p.proveedor_id = oc.proveedor_id;

-- 93. Cumplimiento de abastecimiento por orden y producto
WITH recibido AS (
    SELECT d.orden_id, d.producto_id, SUM(dr.cantidad) AS cantidad_recibida
    FROM detalle_recepcion dr
    JOIN detalle_orden d ON d.detalle_orden_id = dr.detalle_orden_id
    GROUP BY d.orden_id, d.producto_id
)
SELECT oc.orden_id, pr.nombre AS producto, d.cantidad AS cantidad_solicitada,
       COALESCE(rec.cantidad_recibida, 0) AS cantidad_recibida,
       d.cantidad - COALESCE(rec.cantidad_recibida, 0) AS cantidad_pendiente,
       ROUND(COALESCE(rec.cantidad_recibida, 0) / NULLIF(d.cantidad, 0) * 100, 2) AS porcentaje,
       CASE WHEN COALESCE(rec.cantidad_recibida, 0) = 0 THEN 'SIN RECEPCIÓN'
            WHEN COALESCE(rec.cantidad_recibida, 0) / NULLIF(d.cantidad, 0) < 0.5 THEN 'CUMPLIMIENTO BAJO'
            WHEN COALESCE(rec.cantidad_recibida, 0) / NULLIF(d.cantidad, 0) < 0.8 THEN 'CUMPLIMIENTO REGULAR'
            WHEN COALESCE(rec.cantidad_recibida, 0) / NULLIF(d.cantidad, 0) < 1 THEN 'CUMPLIMIENTO ALTO'
            ELSE 'RECEPCIÓN COMPLETA' END AS clasificacion
FROM orden_compra oc
JOIN detalle_orden d ON d.orden_id = oc.orden_id
JOIN producto pr ON pr.producto_id = d.producto_id
LEFT JOIN recibido rec ON rec.orden_id = d.orden_id AND rec.producto_id = d.producto_id;

-- ============================================================
-- BLOQUE IX. Funciones de fecha y tiempo
-- ============================================================

-- 94. Año, mes y día de registro
SELECT orden_id, fecha, YEAR(fecha) AS anio, MONTH(fecha) AS mes, DAY(fecha) AS dia
FROM orden_compra;

-- 95. Fecha de recepción en formato DD/MM/AAAA
SELECT r.documento, p.nombre AS proveedor, DATE_FORMAT(r.fecha, '%d/%m/%Y') AS fecha_recepcion
FROM recepcion r
JOIN orden_compra oc ON oc.orden_id = r.orden_id
JOIN proveedor p ON p.proveedor_id = oc.proveedor_id;

-- 96. Órdenes registradas en el mes y año actuales
SELECT oc.orden_id, p.nombre AS proveedor, a.nombre AS almacen, oc.fecha, oc.estado
FROM orden_compra oc
JOIN proveedor p ON p.proveedor_id = oc.proveedor_id
JOIN almacen a ON a.almacen_id = oc.almacen_id
WHERE YEAR(oc.fecha) = YEAR(CURDATE()) AND MONTH(oc.fecha) = MONTH(CURDATE());

-- 97. Salidas de los últimos 30 días
SELECT s.documento, a.nombre AS almacen, m.nombre AS motivo, u.nombre AS usuario_responsable, s.fecha
FROM salida s
JOIN almacen a ON a.almacen_id = s.almacen_id
JOIN motivo_salida m ON m.motivo_id = s.motivo_id
JOIN usuario u ON u.usuario_id = s.usuario_id
WHERE s.fecha BETWEEN DATE_SUB(NOW(), INTERVAL 30 DAY) AND NOW();

-- 98. Días transcurridos en órdenes emitidas o parciales
SELECT oc.orden_id, p.nombre AS proveedor, oc.fecha, oc.estado,
       DATEDIFF(CURDATE(), DATE(oc.fecha)) AS dias_transcurridos
FROM orden_compra oc
JOIN proveedor p ON p.proveedor_id = oc.proveedor_id
WHERE oc.estado IN ('EMITIDA', 'PARCIAL');

-- 99. Horas hasta la última recepción
SELECT oc.orden_id, p.nombre AS proveedor, oc.fecha,
       MAX(r.fecha) AS fecha_ultima_recepcion,
       TIMESTAMPDIFF(HOUR, oc.fecha, MAX(r.fecha)) AS horas_transcurridas
FROM orden_compra oc
JOIN proveedor p ON p.proveedor_id = oc.proveedor_id
JOIN recepcion r ON r.orden_id = oc.orden_id
WHERE oc.estado = 'RECIBIDA'
GROUP BY oc.orden_id, p.nombre, oc.fecha;

-- 100. Procedimiento de reporte trimestral de abastecimiento
DROP PROCEDURE IF EXISTS sp_reporte_trimestral_abastecimiento;
DELIMITER $$
CREATE PROCEDURE sp_reporte_trimestral_abastecimiento(IN p_anio INT)
BEGIN
    WITH recibido_detalle AS (
        SELECT r.orden_id, d.producto_id,
               SUM(dr.cantidad * d.costo_unitario) AS importe_recibido
        FROM recepcion r
        JOIN detalle_recepcion dr ON dr.recepcion_id = r.recepcion_id
        JOIN detalle_orden d ON d.detalle_orden_id = dr.detalle_orden_id
        WHERE r.fecha <= NOW()
        GROUP BY r.orden_id, d.producto_id
    ),
    recibido_orden AS (
        SELECT orden_id, SUM(importe_recibido) AS importe_recibido
        FROM recibido_detalle
        GROUP BY orden_id
    ),
    resumen_orden AS (
        SELECT oc.orden_id, oc.proveedor_id, oc.estado,
               YEAR(oc.fecha) AS anio, QUARTER(oc.fecha) AS trimestre,
               SUM(d.cantidad * d.costo_unitario) AS importe_solicitado,
               COUNT(DISTINCT d.producto_id) AS productos_distintos,
               COALESCE(ro.importe_recibido, 0) AS importe_recibido
        FROM orden_compra oc
        JOIN detalle_orden d ON d.orden_id = oc.orden_id
        LEFT JOIN recibido_orden ro ON ro.orden_id = oc.orden_id
        WHERE YEAR(oc.fecha) = p_anio AND oc.estado <> 'BORRADOR'
        GROUP BY oc.orden_id, oc.proveedor_id, oc.estado,
                 YEAR(oc.fecha), QUARTER(oc.fecha), ro.importe_recibido
    )
    SELECT anio, trimestre,
           COUNT(*) AS cantidad_ordenes,
           COUNT(DISTINCT proveedor_id) AS proveedores_diferentes,
           SUM(productos_distintos) AS productos_solicitados,
           SUM(importe_solicitado) AS importe_total_solicitado,
           SUM(importe_recibido) AS importe_referencial_recibido,
           SUM(GREATEST(importe_solicitado - importe_recibido, 0)) AS importe_pendiente,
           SUM(estado = 'RECIBIDA') AS ordenes_recibidas,
           SUM(estado = 'PARCIAL') AS ordenes_parciales,
           SUM(estado = 'EMITIDA') AS ordenes_pendientes,
           AVG(importe_solicitado) AS importe_promedio,
           ROUND(SUM(importe_recibido) / NULLIF(SUM(importe_solicitado), 0) * 100, 2) AS porcentaje_cumplimiento,
           CASE
               WHEN SUM(importe_recibido) / NULLIF(SUM(importe_solicitado), 0) < 0.5 THEN 'DEFICIENTE'
               WHEN SUM(importe_recibido) / NULLIF(SUM(importe_solicitado), 0) < 0.75 THEN 'REGULAR'
               WHEN SUM(importe_recibido) / NULLIF(SUM(importe_solicitado), 0) < 0.9 THEN 'BUENO'
               WHEN SUM(importe_recibido) / NULLIF(SUM(importe_solicitado), 0) < 1 THEN 'MUY BUENO'
               ELSE 'EXCELENTE'
           END AS clasificacion
    FROM resumen_orden
    GROUP BY anio, trimestre
    ORDER BY anio, trimestre;
END$$
DELIMITER ;

-- Ejemplo de ejecución:
CALL sp_reporte_trimestral_abastecimiento(2026);
