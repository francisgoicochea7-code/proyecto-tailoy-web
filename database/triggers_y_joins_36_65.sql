USE proyecto_tailoy;

-- ============================================================
-- BLOQUE III. Disparadores (Triggers) - Preguntas 36 a 50
-- ============================================================

DELIMITER //

-- 36. BEFORE INSERT en usuario: limpia espacios del nombre y pasa correo a minúsculas
DROP TRIGGER IF EXISTS `tr_usuario_bi`//
CREATE TRIGGER `tr_usuario_bi`
BEFORE INSERT ON `usuario`
FOR EACH ROW
BEGIN
  SET NEW.nombre = TRIM(NEW.nombre);
  SET NEW.correo = LOWER(TRIM(NEW.correo));
END//

-- 37. BEFORE INSERT en producto: código en mayúsculas y nombre sin espacios extra
DROP TRIGGER IF EXISTS `tr_producto_bi`//
CREATE TRIGGER `tr_producto_bi`
BEFORE INSERT ON `producto`
FOR EACH ROW
BEGIN
  SET NEW.codigo = UPPER(TRIM(NEW.codigo));
  SET NEW.nombre = TRIM(NEW.nombre);
END//

-- 38. BEFORE INSERT en proveedor: valida documento y nombre no vacíos
DROP TRIGGER IF EXISTS `tr_proveedor_bi`//
CREATE TRIGGER `tr_proveedor_bi`
BEFORE INSERT ON `proveedor`
FOR EACH ROW
BEGIN
  IF NEW.documento IS NULL OR TRIM(NEW.documento) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El documento del proveedor no puede estar vacio';
  END IF;
  IF NEW.nombre IS NULL OR TRIM(NEW.nombre) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del proveedor no puede estar vacio';
  END IF;
END//

-- 39. BEFORE INSERT en categoria: nombre en mayúsculas y sin espacios extra
DROP TRIGGER IF EXISTS `tr_categoria_bi`//
CREATE TRIGGER `tr_categoria_bi`
BEFORE INSERT ON `categoria`
FOR EACH ROW
BEGIN
  SET NEW.nombre = UPPER(TRIM(NEW.nombre));
END//

-- 40. BEFORE INSERT en unidad: abreviatura en mayúsculas
DROP TRIGGER IF EXISTS `tr_unidad_bi`//
CREATE TRIGGER `tr_unidad_bi`
BEFORE INSERT ON `unidad`
FOR EACH ROW
BEGIN
  SET NEW.abreviatura = UPPER(TRIM(NEW.abreviatura));
END//

-- 41. BEFORE UPDATE en producto_proveedor: rechaza costos negativos
DROP TRIGGER IF EXISTS `tr_producto_proveedor_bu`//
CREATE TRIGGER `tr_producto_proveedor_bu`
BEFORE UPDATE ON `producto_proveedor`
FOR EACH ROW
BEGIN
  IF NEW.costo_referencial < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El costo referencial no puede ser negativo';
  END IF;
END//

-- 42. BEFORE UPDATE en inventario: impide stock_objetivo < stock_minimo
DROP TRIGGER IF EXISTS `tr_inventario_bu`//
CREATE TRIGGER `tr_inventario_bu`
BEFORE UPDATE ON `inventario`
FOR EACH ROW
BEGIN
  IF NEW.stock_objetivo < NEW.stock_minimo THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El stock objetivo no puede ser inferior al stock minimo';
  END IF;
END//

-- 43. BEFORE INSERT en detalle_orden: valida BORRADOR, producto activo y relación con proveedor
DROP TRIGGER IF EXISTS `tr_detalle_orden_insertar`//
CREATE TRIGGER `tr_detalle_orden_insertar`
BEFORE INSERT ON `detalle_orden`
FOR EACH ROW
BEGIN
  DECLARE ve VARCHAR(15);
  DECLARE v_prov INT;
  DECLARE v_activo TINYINT(1);

  SELECT estado, proveedor_id INTO ve, v_prov
  FROM orden_compra
  WHERE orden_id = NEW.orden_id FOR UPDATE;

  IF ve <> 'BORRADOR' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se agregan lineas a borradores';
  END IF;

  SELECT activo INTO v_activo FROM producto WHERE producto_id = NEW.producto_id;
  IF v_activo IS NULL OR v_activo = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede registrar un producto inactivo o inexistente';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM producto_proveedor
    WHERE producto_id = NEW.producto_id AND proveedor_id = v_prov
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El producto no es ofrecido por el proveedor de la orden';
  END IF;
END//

DELIMITER ;

-- 44-47. Revisión de disparadores existentes
SHOW CREATE TRIGGER `tr_recepcion_stock`;
SELECT dr.detalle_recepcion_id, dr.cantidad, m.movimiento_id, m.fecha
FROM detalle_recepcion dr
INNER JOIN movimiento m ON m.detalle_recepcion_id = dr.detalle_recepcion_id
ORDER BY dr.detalle_recepcion_id DESC LIMIT 5;

SHOW CREATE TRIGGER `tr_salida_stock`;
SHOW CREATE TRIGGER `tr_detalle_orden_insertar`;
SHOW CREATE TRIGGER `tr_detalle_orden_actualizar`;
SHOW CREATE TRIGGER `tr_detalle_orden_eliminar`;
SHOW CREATE TRIGGER `tr_recepcion_no_actualizar`;
SHOW CREATE TRIGGER `tr_recepcion_no_eliminar`;
SHOW CREATE TRIGGER `tr_salida_no_actualizar`;
SHOW CREATE TRIGGER `tr_salida_no_eliminar`;

-- 48. Tabla auditoria_costos y trigger AFTER UPDATE sobre producto_proveedor
CREATE TABLE IF NOT EXISTS `auditoria_costos` (
  `auditoria_id` INT NOT NULL AUTO_INCREMENT,
  `producto_id` INT NOT NULL,
  `proveedor_id` INT NOT NULL,
  `costo_anterior` DECIMAL(12,2) NOT NULL,
  `costo_nuevo` DECIMAL(12,2) NOT NULL,
  `fecha_modificacion` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `usuario_bd` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`auditoria_id`)
) ENGINE=InnoDB;

DELIMITER //
DROP TRIGGER IF EXISTS `tr_auditoria_costos_au`//
CREATE TRIGGER `tr_auditoria_costos_au`
AFTER UPDATE ON `producto_proveedor`
FOR EACH ROW
BEGIN
  IF OLD.costo_referencial <> NEW.costo_referencial THEN
    INSERT INTO auditoria_costos (
      producto_id, proveedor_id, costo_anterior, costo_nuevo, fecha_modificacion, usuario_bd
    ) VALUES (
      NEW.producto_id, NEW.proveedor_id, OLD.costo_referencial, NEW.costo_referencial, NOW(), CURRENT_USER()
    );
  END IF;
END//
DELIMITER ;

-- 49. Tabla auditoria_orden y trigger AFTER UPDATE sobre orden_compra
CREATE TABLE IF NOT EXISTS `auditoria_orden` (
  `auditoria_id` INT NOT NULL AUTO_INCREMENT,
  `orden_id` INT NOT NULL,
  `estado_anterior` VARCHAR(15) NOT NULL,
  `estado_nuevo` VARCHAR(15) NOT NULL,
  `fecha_modificacion` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `usuario_bd` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`auditoria_id`)
) ENGINE=InnoDB;

DELIMITER //
DROP TRIGGER IF EXISTS `tr_auditoria_orden_au`//
CREATE TRIGGER `tr_auditoria_orden_au`
AFTER UPDATE ON `orden_compra`
FOR EACH ROW
BEGIN
  IF OLD.estado <> NEW.estado THEN
    INSERT INTO auditoria_orden (
      orden_id, estado_anterior, estado_nuevo, fecha_modificacion, usuario_bd
    ) VALUES (
      NEW.orden_id, OLD.estado, NEW.estado, NOW(), CURRENT_USER()
    );
  END IF;
END//
DELIMITER ;

-- 50. Tabla alerta_inventario y trigger AFTER UPDATE sobre inventario
CREATE TABLE IF NOT EXISTS `alerta_inventario` (
  `alerta_id` INT NOT NULL AUTO_INCREMENT,
  `almacen_id` INT NOT NULL,
  `producto_id` INT NOT NULL,
  `stock_anterior` DECIMAL(12,2) NOT NULL,
  `stock_actual` DECIMAL(12,2) NOT NULL,
  `stock_minimo` DECIMAL(12,2) NOT NULL,
  `fecha_alerta` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`alerta_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DELIMITER //
DROP TRIGGER IF EXISTS `tr_alerta_inventario_au`//
CREATE TRIGGER `tr_alerta_inventario_au`
AFTER UPDATE ON `inventario`
FOR EACH ROW
BEGIN
  IF OLD.stock > OLD.stock_minimo AND NEW.stock <= NEW.stock_minimo THEN
    INSERT INTO alerta_inventario (
      almacen_id, producto_id, stock_anterior, stock_actual, stock_minimo, fecha_alerta
    ) VALUES (
      NEW.almacen_id, NEW.producto_id, OLD.stock, NEW.stock, NEW.stock_minimo, NOW()
    );
  END IF;
END//
DELIMITER ;

-- ============================================================
-- BLOQUE IV. Consultas utilizando INNER JOIN - Preguntas 51 a 65
-- ============================================================

-- 51. Tienda, dirección y almacenes
SELECT t.nombre AS tienda, t.direccion, a.nombre AS almacen
FROM tienda t
INNER JOIN almacen a ON a.tienda_id = t.tienda_id
ORDER BY t.nombre, a.nombre;

-- 52. Usuario, correo y rol
SELECT u.usuario_id, u.nombre AS usuario, u.correo, r.nombre AS rol
FROM usuario u
INNER JOIN rol r ON r.rol_id = u.rol_id
ORDER BY u.usuario_id;

-- 53. Producto y categoría
SELECT p.codigo, p.nombre AS producto, c.nombre AS categoria
FROM producto p
INNER JOIN categoria c ON c.categoria_id = p.categoria_id
ORDER BY c.nombre, p.nombre;

-- 54. Producto, categoría, marca y unidad
SELECT p.codigo, p.nombre AS producto, c.nombre AS categoria, m.nombre AS marca, u.nombre AS unidad_medida
FROM producto p
INNER JOIN categoria c ON c.categoria_id = p.categoria_id
INNER JOIN marca m ON m.marca_id = p.marca_id
INNER JOIN unidad u ON u.unidad_id = p.unidad_id
ORDER BY p.codigo;

-- 55. Proveedor, producto y costo referencial
SELECT pr.documento, pr.nombre AS proveedor, p.codigo, p.nombre AS producto, pp.costo_referencial
FROM producto_proveedor pp
INNER JOIN proveedor pr ON pr.proveedor_id = pp.proveedor_id
INNER JOIN producto p ON p.producto_id = pp.producto_id
ORDER BY pr.nombre, p.nombre;

-- 56. Stock por almacén
SELECT a.nombre AS almacen, p.codigo, p.nombre AS producto, i.stock, i.stock_minimo, i.stock_objetivo
FROM inventario i
INNER JOIN almacen a ON a.almacen_id = i.almacen_id
INNER JOIN producto p ON p.producto_id = i.producto_id
ORDER BY a.nombre, p.codigo;

-- 57. Órdenes de compra
SELECT oc.orden_id, pr.nombre AS proveedor, a.nombre AS almacen, u.nombre AS usuario_responsable, oc.fecha, oc.estado
FROM orden_compra oc
INNER JOIN proveedor pr ON pr.proveedor_id = oc.proveedor_id
INNER JOIN almacen a ON a.almacen_id = oc.almacen_id
INNER JOIN usuario u ON u.usuario_id = oc.usuario_id
ORDER BY oc.orden_id;

-- 58. Detalle de órdenes con importe parcial
SELECT d.orden_id, p.codigo, p.nombre AS producto, d.cantidad, d.costo_unitario, (d.cantidad * d.costo_unitario) AS importe_parcial
FROM detalle_orden d
INNER JOIN producto p ON p.producto_id = d.producto_id
ORDER BY d.orden_id, p.codigo;

-- 59. Órdenes emitidas en intervalo de fechas
SELECT oc.orden_id, pr.nombre AS proveedor, a.nombre AS almacen, u.nombre AS usuario_responsable, oc.fecha, oc.estado
FROM orden_compra oc
INNER JOIN proveedor pr ON pr.proveedor_id = oc.proveedor_id
INNER JOIN almacen a ON a.almacen_id = oc.almacen_id
INNER JOIN usuario u ON u.usuario_id = oc.usuario_id
WHERE oc.estado IN ('EMITIDA', 'PARCIAL', 'RECIBIDA')
  AND oc.fecha BETWEEN '2026-01-01 00:00:00' AND '2026-12-31 23:59:59'
ORDER BY oc.fecha DESC;

-- 60. Recepciones por orden y usuario
SELECT r.documento AS documento_recepcion, oc.orden_id, pr.nombre AS proveedor, r.fecha AS fecha_recepcion, u.nombre AS usuario_responsable
FROM recepcion r
INNER JOIN orden_compra oc ON oc.orden_id = r.orden_id
INNER JOIN proveedor pr ON pr.proveedor_id = oc.proveedor_id
INNER JOIN usuario u ON u.usuario_id = r.usuario_id
ORDER BY r.fecha DESC;

-- 61. Detalle de recepciones
SELECT r.documento AS documento_recepcion, pr.nombre AS proveedor, p.codigo, p.nombre AS producto, dr.cantidad AS cantidad_recibida
FROM detalle_recepcion dr
INNER JOIN recepcion r ON r.recepcion_id = dr.recepcion_id
INNER JOIN detalle_orden d ON d.detalle_orden_id = dr.detalle_orden_id
INNER JOIN orden_compra oc ON oc.orden_id = d.orden_id
INNER JOIN proveedor pr ON pr.proveedor_id = oc.proveedor_id
INNER JOIN producto p ON p.producto_id = d.producto_id
ORDER BY r.documento, p.codigo;

-- 62. Salidas por almacén y motivo
SELECT s.documento AS documento_salida, a.nombre AS almacen, u.nombre AS usuario_responsable, ms.nombre AS motivo_salida, s.fecha
FROM salida s
INNER JOIN almacen a ON a.almacen_id = s.almacen_id
INNER JOIN usuario u ON u.usuario_id = s.usuario_id
INNER JOIN motivo_salida ms ON ms.motivo_id = s.motivo_id
ORDER BY s.fecha DESC;

-- 63. Detalle de salidas
SELECT s.documento AS documento_salida, p.codigo, p.nombre AS producto, c.nombre AS categoria, ds.cantidad AS cantidad_retirada, u.nombre AS unidad_medida
FROM detalle_salida ds
INNER JOIN salida s ON s.salida_id = ds.salida_id
INNER JOIN producto p ON p.producto_id = ds.producto_id
INNER JOIN categoria c ON c.categoria_id = p.categoria_id
INNER JOIN unidad u ON u.unidad_id = p.unidad_id
ORDER BY s.documento, p.codigo;

-- 64. Movimientos de entrada
SELECT m.movimiento_id, r.documento AS documento_recepcion, pr.nombre AS proveedor, p.nombre AS producto, dr.cantidad AS cantidad_recibida, m.fecha AS fecha_movimiento
FROM movimiento m
INNER JOIN detalle_recepcion dr ON dr.detalle_recepcion_id = m.detalle_recepcion_id
INNER JOIN recepcion r ON r.recepcion_id = dr.recepcion_id
INNER JOIN detalle_orden d ON d.detalle_orden_id = dr.detalle_orden_id
INNER JOIN orden_compra oc ON oc.orden_id = d.orden_id
INNER JOIN proveedor pr ON pr.proveedor_id = oc.proveedor_id
INNER JOIN producto p ON p.producto_id = d.producto_id
ORDER BY m.movimiento_id;

-- 65. Movimientos de salida
SELECT m.movimiento_id, s.documento AS documento_salida, a.nombre AS almacen, p.nombre AS producto, ds.cantidad AS cantidad_retirada, ms.nombre AS motivo, u.nombre AS usuario_responsable
FROM movimiento m
INNER JOIN detalle_salida ds ON ds.detalle_salida_id = m.detalle_salida_id
INNER JOIN salida s ON s.salida_id = ds.salida_id
INNER JOIN almacen a ON a.almacen_id = s.almacen_id
INNER JOIN producto p ON p.producto_id = ds.producto_id
INNER JOIN motivo_salida ms ON ms.motivo_id = s.motivo_id
INNER JOIN usuario u ON u.usuario_id = s.usuario_id
ORDER BY m.movimiento_id;
