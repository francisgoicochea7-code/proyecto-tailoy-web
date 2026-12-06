-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: proyecto_tailoy
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `proyecto_tailoy`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `proyecto_tailoy` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `proyecto_tailoy`;

--
-- Table structure for table `alerta_inventario`
--

DROP TABLE IF EXISTS `alerta_inventario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `alerta_inventario` (
  `alerta_id` int NOT NULL AUTO_INCREMENT,
  `almacen_id` int NOT NULL,
  `producto_id` int NOT NULL,
  `stock_anterior` decimal(12,2) NOT NULL,
  `stock_actual` decimal(12,2) NOT NULL,
  `stock_minimo` decimal(12,2) NOT NULL,
  `fecha_alerta` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`alerta_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `almacen`
--

DROP TABLE IF EXISTS `almacen`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `almacen` (
  `almacen_id` int NOT NULL AUTO_INCREMENT,
  `tienda_id` int NOT NULL,
  `nombre` varchar(100) NOT NULL,
  PRIMARY KEY (`almacen_id`),
  UNIQUE KEY `tienda_id` (`tienda_id`,`nombre`),
  CONSTRAINT `almacen_ibfk_1` FOREIGN KEY (`tienda_id`) REFERENCES `tienda` (`tienda_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `auditoria_costos`
--

DROP TABLE IF EXISTS `auditoria_costos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auditoria_costos` (
  `auditoria_id` int NOT NULL AUTO_INCREMENT,
  `producto_id` int NOT NULL,
  `proveedor_id` int NOT NULL,
  `costo_anterior` decimal(12,2) NOT NULL,
  `costo_nuevo` decimal(12,2) NOT NULL,
  `fecha_modificacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `usuario_bd` varchar(100) NOT NULL,
  PRIMARY KEY (`auditoria_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `auditoria_orden`
--

DROP TABLE IF EXISTS `auditoria_orden`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auditoria_orden` (
  `auditoria_id` int NOT NULL AUTO_INCREMENT,
  `orden_id` int NOT NULL,
  `estado_anterior` varchar(15) NOT NULL,
  `estado_nuevo` varchar(15) NOT NULL,
  `fecha_modificacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `usuario_bd` varchar(100) NOT NULL,
  PRIMARY KEY (`auditoria_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `categoria`
--

DROP TABLE IF EXISTS `categoria`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categoria` (
  `categoria_id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(80) NOT NULL,
  PRIMARY KEY (`categoria_id`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_categoria_bi` BEFORE INSERT ON `categoria` FOR EACH ROW BEGIN
  SET NEW.nombre = UPPER(TRIM(NEW.nombre));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `detalle_orden`
--

DROP TABLE IF EXISTS `detalle_orden`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `detalle_orden` (
  `detalle_orden_id` int NOT NULL AUTO_INCREMENT,
  `orden_id` int NOT NULL,
  `producto_id` int NOT NULL,
  `cantidad` decimal(12,2) NOT NULL,
  `costo_unitario` decimal(12,2) NOT NULL,
  PRIMARY KEY (`detalle_orden_id`),
  UNIQUE KEY `orden_id` (`orden_id`,`producto_id`),
  KEY `producto_id` (`producto_id`),
  CONSTRAINT `detalle_orden_ibfk_1` FOREIGN KEY (`orden_id`) REFERENCES `orden_compra` (`orden_id`),
  CONSTRAINT `detalle_orden_ibfk_2` FOREIGN KEY (`producto_id`) REFERENCES `producto` (`producto_id`),
  CONSTRAINT `detalle_orden_chk_1` CHECK ((`cantidad` > 0)),
  CONSTRAINT `detalle_orden_chk_2` CHECK ((`costo_unitario` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_detalle_orden_insertar` BEFORE INSERT ON `detalle_orden` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_detalle_orden_actualizar` BEFORE UPDATE ON `detalle_orden` FOR EACH ROW BEGIN
 DECLARE ve VARCHAR(15);
 IF NEW.orden_id<>OLD.orden_id THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No se cambia la orden de una linea'; END IF;
 SELECT estado INTO ve FROM orden_compra WHERE orden_id=OLD.orden_id FOR UPDATE;
 IF ve<>'BORRADOR' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Orden emitida inmutable'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_detalle_orden_eliminar` BEFORE DELETE ON `detalle_orden` FOR EACH ROW BEGIN
 DECLARE ve VARCHAR(15);
 SELECT estado INTO ve FROM orden_compra WHERE orden_id=OLD.orden_id FOR UPDATE;
 IF ve<>'BORRADOR' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Orden emitida inmutable'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `detalle_recepcion`
--

DROP TABLE IF EXISTS `detalle_recepcion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `detalle_recepcion` (
  `detalle_recepcion_id` int NOT NULL AUTO_INCREMENT,
  `recepcion_id` int NOT NULL,
  `detalle_orden_id` int NOT NULL,
  `cantidad` decimal(12,2) NOT NULL,
  PRIMARY KEY (`detalle_recepcion_id`),
  UNIQUE KEY `recepcion_id` (`recepcion_id`,`detalle_orden_id`),
  KEY `detalle_orden_id` (`detalle_orden_id`),
  CONSTRAINT `detalle_recepcion_ibfk_1` FOREIGN KEY (`recepcion_id`) REFERENCES `recepcion` (`recepcion_id`),
  CONSTRAINT `detalle_recepcion_ibfk_2` FOREIGN KEY (`detalle_orden_id`) REFERENCES `detalle_orden` (`detalle_orden_id`),
  CONSTRAINT `detalle_recepcion_chk_1` CHECK ((`cantidad` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_recepcion_stock` AFTER INSERT ON `detalle_recepcion` FOR EACH ROW BEGIN
 DECLARE va INT DEFAULT NULL; DECLARE vp INT DEFAULT NULL;
 SELECT oc.almacen_id,d.producto_id INTO va,vp FROM recepcion r JOIN orden_compra oc ON oc.orden_id=r.orden_id JOIN detalle_orden d ON d.orden_id=oc.orden_id AND d.detalle_orden_id=NEW.detalle_orden_id WHERE r.recepcion_id=NEW.recepcion_id;
 IF va IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Linea ajena a la orden'; END IF;
 INSERT INTO inventario(almacen_id,producto_id,stock) VALUES(va,vp,NEW.cantidad) ON DUPLICATE KEY UPDATE stock=stock+NEW.cantidad;
 INSERT INTO movimiento(detalle_recepcion_id) VALUES(NEW.detalle_recepcion_id);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_recepcion_no_actualizar` BEFORE UPDATE ON `detalle_recepcion` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Recepcion confirmada inmutable'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_recepcion_no_eliminar` BEFORE DELETE ON `detalle_recepcion` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Recepcion confirmada inmutable'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `detalle_salida`
--

DROP TABLE IF EXISTS `detalle_salida`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `detalle_salida` (
  `detalle_salida_id` int NOT NULL AUTO_INCREMENT,
  `salida_id` int NOT NULL,
  `producto_id` int NOT NULL,
  `cantidad` decimal(12,2) NOT NULL,
  PRIMARY KEY (`detalle_salida_id`),
  UNIQUE KEY `salida_id` (`salida_id`,`producto_id`),
  KEY `producto_id` (`producto_id`),
  CONSTRAINT `detalle_salida_ibfk_1` FOREIGN KEY (`salida_id`) REFERENCES `salida` (`salida_id`),
  CONSTRAINT `detalle_salida_ibfk_2` FOREIGN KEY (`producto_id`) REFERENCES `producto` (`producto_id`),
  CONSTRAINT `detalle_salida_chk_1` CHECK ((`cantidad` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_salida_stock` AFTER INSERT ON `detalle_salida` FOR EACH ROW BEGIN
 DECLARE va INT;
 SELECT almacen_id INTO va FROM salida WHERE salida_id=NEW.salida_id;
 UPDATE inventario SET stock=stock-NEW.cantidad WHERE almacen_id=va AND producto_id=NEW.producto_id AND stock>=NEW.cantidad;
 IF ROW_COUNT()<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Stock insuficiente'; END IF;
 INSERT INTO movimiento(detalle_salida_id) VALUES(NEW.detalle_salida_id);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_salida_no_actualizar` BEFORE UPDATE ON `detalle_salida` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Salida confirmada inmutable'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_salida_no_eliminar` BEFORE DELETE ON `detalle_salida` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Salida confirmada inmutable'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `inventario`
--

DROP TABLE IF EXISTS `inventario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inventario` (
  `almacen_id` int NOT NULL,
  `producto_id` int NOT NULL,
  `stock` decimal(12,2) NOT NULL DEFAULT '0.00',
  `stock_minimo` decimal(12,2) NOT NULL DEFAULT '5.00',
  `stock_objetivo` decimal(12,2) NOT NULL DEFAULT '20.00',
  PRIMARY KEY (`almacen_id`,`producto_id`),
  KEY `producto_id` (`producto_id`),
  CONSTRAINT `inventario_ibfk_1` FOREIGN KEY (`almacen_id`) REFERENCES `almacen` (`almacen_id`),
  CONSTRAINT `inventario_ibfk_2` FOREIGN KEY (`producto_id`) REFERENCES `producto` (`producto_id`),
  CONSTRAINT `inventario_chk_1` CHECK ((`stock` >= 0)),
  CONSTRAINT `inventario_chk_2` CHECK ((`stock_minimo` >= 0)),
  CONSTRAINT `inventario_chk_3` CHECK ((`stock_objetivo` >= `stock_minimo`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_inventario_bu` BEFORE UPDATE ON `inventario` FOR EACH ROW BEGIN
  IF NEW.stock_objetivo < NEW.stock_minimo THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El stock objetivo no puede ser inferior al stock minimo';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_alerta_inventario_au` AFTER UPDATE ON `inventario` FOR EACH ROW BEGIN
  IF OLD.stock > OLD.stock_minimo AND NEW.stock <= NEW.stock_minimo THEN
    INSERT INTO alerta_inventario (
      almacen_id, producto_id, stock_anterior, stock_actual, stock_minimo, fecha_alerta
    ) VALUES (
      NEW.almacen_id, NEW.producto_id, OLD.stock, NEW.stock, NEW.stock_minimo, NOW()
    );
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `marca`
--

DROP TABLE IF EXISTS `marca`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `marca` (
  `marca_id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(80) NOT NULL,
  PRIMARY KEY (`marca_id`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `motivo_salida`
--

DROP TABLE IF EXISTS `motivo_salida`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `motivo_salida` (
  `motivo_id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(80) NOT NULL,
  PRIMARY KEY (`motivo_id`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `movimiento`
--

DROP TABLE IF EXISTS `movimiento`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `movimiento` (
  `movimiento_id` bigint NOT NULL AUTO_INCREMENT,
  `detalle_recepcion_id` int DEFAULT NULL,
  `detalle_salida_id` int DEFAULT NULL,
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`movimiento_id`),
  UNIQUE KEY `detalle_recepcion_id` (`detalle_recepcion_id`),
  UNIQUE KEY `detalle_salida_id` (`detalle_salida_id`),
  KEY `ix_movimiento_fecha` (`fecha`),
  CONSTRAINT `movimiento_ibfk_1` FOREIGN KEY (`detalle_recepcion_id`) REFERENCES `detalle_recepcion` (`detalle_recepcion_id`),
  CONSTRAINT `movimiento_ibfk_2` FOREIGN KEY (`detalle_salida_id`) REFERENCES `detalle_salida` (`detalle_salida_id`),
  CONSTRAINT `movimiento_chk_1` CHECK ((((`detalle_recepcion_id` is not null) and (`detalle_salida_id` is null)) or ((`detalle_recepcion_id` is null) and (`detalle_salida_id` is not null))))
) ENGINE=InnoDB AUTO_INCREMENT=55 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `orden_compra`
--

DROP TABLE IF EXISTS `orden_compra`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orden_compra` (
  `orden_id` int NOT NULL AUTO_INCREMENT,
  `proveedor_id` int NOT NULL,
  `almacen_id` int NOT NULL,
  `usuario_id` int NOT NULL,
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` varchar(15) NOT NULL DEFAULT 'BORRADOR',
  PRIMARY KEY (`orden_id`),
  KEY `proveedor_id` (`proveedor_id`),
  KEY `almacen_id` (`almacen_id`),
  KEY `usuario_id` (`usuario_id`),
  KEY `ix_orden_fecha` (`fecha`),
  CONSTRAINT `orden_compra_ibfk_1` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedor` (`proveedor_id`),
  CONSTRAINT `orden_compra_ibfk_2` FOREIGN KEY (`almacen_id`) REFERENCES `almacen` (`almacen_id`),
  CONSTRAINT `orden_compra_ibfk_3` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`usuario_id`),
  CONSTRAINT `orden_compra_chk_1` CHECK ((`estado` in (_utf8mb4'BORRADOR',_utf8mb4'EMITIDA',_utf8mb4'PARCIAL',_utf8mb4'RECIBIDA')))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_auditoria_orden_au` AFTER UPDATE ON `orden_compra` FOR EACH ROW BEGIN
  IF OLD.estado <> NEW.estado THEN
    INSERT INTO auditoria_orden (
      orden_id, estado_anterior, estado_nuevo, fecha_modificacion, usuario_bd
    ) VALUES (
      NEW.orden_id, OLD.estado, NEW.estado, NOW(), CURRENT_USER()
    );
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `producto`
--

DROP TABLE IF EXISTS `producto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `producto` (
  `producto_id` int NOT NULL AUTO_INCREMENT,
  `categoria_id` int NOT NULL,
  `marca_id` int NOT NULL,
  `unidad_id` int NOT NULL,
  `codigo` varchar(30) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`producto_id`),
  UNIQUE KEY `codigo` (`codigo`),
  KEY `categoria_id` (`categoria_id`),
  KEY `marca_id` (`marca_id`),
  KEY `unidad_id` (`unidad_id`),
  CONSTRAINT `producto_ibfk_1` FOREIGN KEY (`categoria_id`) REFERENCES `categoria` (`categoria_id`),
  CONSTRAINT `producto_ibfk_2` FOREIGN KEY (`marca_id`) REFERENCES `marca` (`marca_id`),
  CONSTRAINT `producto_ibfk_3` FOREIGN KEY (`unidad_id`) REFERENCES `unidad` (`unidad_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_producto_bi` BEFORE INSERT ON `producto` FOR EACH ROW BEGIN
  SET NEW.codigo = UPPER(TRIM(NEW.codigo));
  SET NEW.nombre = TRIM(NEW.nombre);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `producto_proveedor`
--

DROP TABLE IF EXISTS `producto_proveedor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `producto_proveedor` (
  `producto_id` int NOT NULL,
  `proveedor_id` int NOT NULL,
  `costo_referencial` decimal(12,2) NOT NULL,
  PRIMARY KEY (`producto_id`,`proveedor_id`),
  KEY `proveedor_id` (`proveedor_id`),
  CONSTRAINT `producto_proveedor_ibfk_1` FOREIGN KEY (`producto_id`) REFERENCES `producto` (`producto_id`),
  CONSTRAINT `producto_proveedor_ibfk_2` FOREIGN KEY (`proveedor_id`) REFERENCES `proveedor` (`proveedor_id`),
  CONSTRAINT `producto_proveedor_chk_1` CHECK ((`costo_referencial` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_producto_proveedor_bu` BEFORE UPDATE ON `producto_proveedor` FOR EACH ROW BEGIN
  IF NEW.costo_referencial < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El costo referencial no puede ser negativo';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_auditoria_costos_au` AFTER UPDATE ON `producto_proveedor` FOR EACH ROW BEGIN
  IF OLD.costo_referencial <> NEW.costo_referencial THEN
    INSERT INTO auditoria_costos (
      producto_id, proveedor_id, costo_anterior, costo_nuevo, fecha_modificacion, usuario_bd
    ) VALUES (
      NEW.producto_id, NEW.proveedor_id, OLD.costo_referencial, NEW.costo_referencial, NOW(), CURRENT_USER()
    );
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `proveedor`
--

DROP TABLE IF EXISTS `proveedor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `proveedor` (
  `proveedor_id` int NOT NULL AUTO_INCREMENT,
  `documento` varchar(20) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `telefono` varchar(30) DEFAULT NULL,
  `correo` varchar(150) DEFAULT NULL,
  PRIMARY KEY (`proveedor_id`),
  UNIQUE KEY `documento` (`documento`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_proveedor_bi` BEFORE INSERT ON `proveedor` FOR EACH ROW BEGIN
  IF NEW.documento IS NULL OR TRIM(NEW.documento) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El documento del proveedor no puede estar vacio';
  END IF;
  IF NEW.nombre IS NULL OR TRIM(NEW.nombre) = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nombre del proveedor no puede estar vacio';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `recepcion`
--

DROP TABLE IF EXISTS `recepcion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recepcion` (
  `recepcion_id` int NOT NULL AUTO_INCREMENT,
  `orden_id` int NOT NULL,
  `usuario_id` int NOT NULL,
  `documento` varchar(60) NOT NULL,
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`recepcion_id`),
  UNIQUE KEY `orden_id` (`orden_id`,`documento`),
  KEY `usuario_id` (`usuario_id`),
  KEY `ix_recepcion_fecha` (`fecha`),
  CONSTRAINT `recepcion_ibfk_1` FOREIGN KEY (`orden_id`) REFERENCES `orden_compra` (`orden_id`),
  CONSTRAINT `recepcion_ibfk_2` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`usuario_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `rol`
--

DROP TABLE IF EXISTS `rol`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rol` (
  `rol_id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  PRIMARY KEY (`rol_id`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `salida`
--

DROP TABLE IF EXISTS `salida`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `salida` (
  `salida_id` int NOT NULL AUTO_INCREMENT,
  `almacen_id` int NOT NULL,
  `usuario_id` int NOT NULL,
  `motivo_id` int NOT NULL,
  `documento` varchar(60) NOT NULL,
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`salida_id`),
  UNIQUE KEY `almacen_id` (`almacen_id`,`documento`),
  KEY `usuario_id` (`usuario_id`),
  KEY `motivo_id` (`motivo_id`),
  KEY `ix_salida_fecha` (`fecha`),
  CONSTRAINT `salida_ibfk_1` FOREIGN KEY (`almacen_id`) REFERENCES `almacen` (`almacen_id`),
  CONSTRAINT `salida_ibfk_2` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`usuario_id`),
  CONSTRAINT `salida_ibfk_3` FOREIGN KEY (`motivo_id`) REFERENCES `motivo_salida` (`motivo_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `tienda`
--

DROP TABLE IF EXISTS `tienda`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tienda` (
  `tienda_id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) NOT NULL,
  `direccion` varchar(200) NOT NULL,
  PRIMARY KEY (`tienda_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `unidad`
--

DROP TABLE IF EXISTS `unidad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `unidad` (
  `unidad_id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `abreviatura` varchar(10) NOT NULL,
  PRIMARY KEY (`unidad_id`),
  UNIQUE KEY `nombre` (`nombre`),
  UNIQUE KEY `abreviatura` (`abreviatura`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_unidad_bi` BEFORE INSERT ON `unidad` FOR EACH ROW BEGIN
  SET NEW.abreviatura = UPPER(TRIM(NEW.abreviatura));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `usuario`
--

DROP TABLE IF EXISTS `usuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario` (
  `usuario_id` int NOT NULL AUTO_INCREMENT,
  `rol_id` int NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `correo` varchar(150) NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`usuario_id`),
  UNIQUE KEY `correo` (`correo`),
  KEY `rol_id` (`rol_id`),
  CONSTRAINT `usuario_ibfk_1` FOREIGN KEY (`rol_id`) REFERENCES `rol` (`rol_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_usuario_bi` BEFORE INSERT ON `usuario` FOR EACH ROW BEGIN
  SET NEW.nombre = TRIM(NEW.nombre);
  SET NEW.correo = LOWER(TRIM(NEW.correo));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `vw_bi_abc`
--

DROP TABLE IF EXISTS `vw_bi_abc`;
/*!50001 DROP VIEW IF EXISTS `vw_bi_abc`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_bi_abc` AS SELECT 
 1 AS `almacen_id`,
 1 AS `producto_id`,
 1 AS `producto`,
 1 AS `valor_referencial`,
 1 AS `porcentaje_acumulado`,
 1 AS `clase`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_catalogo_productos`
--

DROP TABLE IF EXISTS `vw_catalogo_productos`;
/*!50001 DROP VIEW IF EXISTS `vw_catalogo_productos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_catalogo_productos` AS SELECT 
 1 AS `codigo`,
 1 AS `producto`,
 1 AS `categoria`,
 1 AS `marca`,
 1 AS `unidad`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_comparacion_costos`
--

DROP TABLE IF EXISTS `vw_comparacion_costos`;
/*!50001 DROP VIEW IF EXISTS `vw_comparacion_costos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_comparacion_costos` AS SELECT 
 1 AS `codigo`,
 1 AS `producto`,
 1 AS `cantidad_proveedores`,
 1 AS `costo_minimo`,
 1 AS `costo_maximo`,
 1 AS `costo_promedio`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_conciliacion`
--

DROP TABLE IF EXISTS `vw_conciliacion`;
/*!50001 DROP VIEW IF EXISTS `vw_conciliacion`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_conciliacion` AS SELECT 
 1 AS `almacen_id`,
 1 AS `producto_id`,
 1 AS `stock`,
 1 AS `saldo_movimientos`,
 1 AS `diferencia`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_consumo_mensual`
--

DROP TABLE IF EXISTS `vw_consumo_mensual`;
/*!50001 DROP VIEW IF EXISTS `vw_consumo_mensual`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_consumo_mensual` AS SELECT 
 1 AS `periodo`,
 1 AS `almacen_id`,
 1 AS `producto_id`,
 1 AS `producto`,
 1 AS `unidad`,
 1 AS `motivo`,
 1 AS `cantidad_salida`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_detalle_compras`
--

DROP TABLE IF EXISTS `vw_detalle_compras`;
/*!50001 DROP VIEW IF EXISTS `vw_detalle_compras`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_detalle_compras` AS SELECT 
 1 AS `orden_id`,
 1 AS `codigo`,
 1 AS `producto`,
 1 AS `cantidad_solicitada`,
 1 AS `costo_unitario`,
 1 AS `importe_parcial`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_detalle_recepciones`
--

DROP TABLE IF EXISTS `vw_detalle_recepciones`;
/*!50001 DROP VIEW IF EXISTS `vw_detalle_recepciones`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_detalle_recepciones` AS SELECT 
 1 AS `documento`,
 1 AS `codigo`,
 1 AS `producto`,
 1 AS `cantidad_recibida`,
 1 AS `costo_unitario`,
 1 AS `importe_recibido`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_importe_ordenes`
--

DROP TABLE IF EXISTS `vw_importe_ordenes`;
/*!50001 DROP VIEW IF EXISTS `vw_importe_ordenes`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_importe_ordenes` AS SELECT 
 1 AS `orden_id`,
 1 AS `proveedor`,
 1 AS `fecha`,
 1 AS `estado`,
 1 AS `cantidad_lineas`,
 1 AS `importe_total`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_indicadores_almacen`
--

DROP TABLE IF EXISTS `vw_indicadores_almacen`;
/*!50001 DROP VIEW IF EXISTS `vw_indicadores_almacen`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_indicadores_almacen` AS SELECT 
 1 AS `almacen_id`,
 1 AS `almacen`,
 1 AS `productos_configurados`,
 1 AS `productos_sin_stock`,
 1 AS `productos_criticos`,
 1 AS `productos_reposicion`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_inventario_valorizado`
--

DROP TABLE IF EXISTS `vw_inventario_valorizado`;
/*!50001 DROP VIEW IF EXISTS `vw_inventario_valorizado`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_inventario_valorizado` AS SELECT 
 1 AS `almacen`,
 1 AS `producto`,
 1 AS `stock_actual`,
 1 AS `costo_minimo`,
 1 AS `importe`,
 1 AS `estado_costo`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_kardex`
--

DROP TABLE IF EXISTS `vw_kardex`;
/*!50001 DROP VIEW IF EXISTS `vw_kardex`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_kardex` AS SELECT 
 1 AS `movimiento_id`,
 1 AS `fecha`,
 1 AS `almacen_id`,
 1 AS `producto_id`,
 1 AS `tipo`,
 1 AS `cantidad`,
 1 AS `cantidad_neta`,
 1 AS `documento`,
 1 AS `usuario_id`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_ordenes_completas`
--

DROP TABLE IF EXISTS `vw_ordenes_completas`;
/*!50001 DROP VIEW IF EXISTS `vw_ordenes_completas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_ordenes_completas` AS SELECT 
 1 AS `orden_id`,
 1 AS `proveedor`,
 1 AS `almacen`,
 1 AS `usuario`,
 1 AS `fecha`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_pendiente_compra`
--

DROP TABLE IF EXISTS `vw_pendiente_compra`;
/*!50001 DROP VIEW IF EXISTS `vw_pendiente_compra`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_pendiente_compra` AS SELECT 
 1 AS `orden_id`,
 1 AS `estado`,
 1 AS `proveedor_id`,
 1 AS `almacen_id`,
 1 AS `detalle_orden_id`,
 1 AS `producto_id`,
 1 AS `producto`,
 1 AS `solicitado`,
 1 AS `recibido`,
 1 AS `pendiente`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_productos_activos`
--

DROP TABLE IF EXISTS `vw_productos_activos`;
/*!50001 DROP VIEW IF EXISTS `vw_productos_activos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_productos_activos` AS SELECT 
 1 AS `codigo`,
 1 AS `producto`,
 1 AS `categoria`,
 1 AS `marca`,
 1 AS `unidad`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_proveedores_productos`
--

DROP TABLE IF EXISTS `vw_proveedores_productos`;
/*!50001 DROP VIEW IF EXISTS `vw_proveedores_productos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_proveedores_productos` AS SELECT 
 1 AS `documento`,
 1 AS `proveedor`,
 1 AS `codigo`,
 1 AS `producto`,
 1 AS `costo_referencial`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_recepciones_proveedores`
--

DROP TABLE IF EXISTS `vw_recepciones_proveedores`;
/*!50001 DROP VIEW IF EXISTS `vw_recepciones_proveedores`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_recepciones_proveedores` AS SELECT 
 1 AS `recepcion_id`,
 1 AS `orden_id`,
 1 AS `proveedor`,
 1 AS `documento`,
 1 AS `fecha`,
 1 AS `usuario`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_reposicion`
--

DROP TABLE IF EXISTS `vw_reposicion`;
/*!50001 DROP VIEW IF EXISTS `vw_reposicion`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_reposicion` AS SELECT 
 1 AS `almacen_id`,
 1 AS `almacen`,
 1 AS `producto_id`,
 1 AS `codigo`,
 1 AS `producto`,
 1 AS `categoria`,
 1 AS `unidad`,
 1 AS `stock`,
 1 AS `stock_minimo`,
 1 AS `stock_objetivo`,
 1 AS `cantidad_sugerida`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_resumen_abastecimiento`
--

DROP TABLE IF EXISTS `vw_resumen_abastecimiento`;
/*!50001 DROP VIEW IF EXISTS `vw_resumen_abastecimiento`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_resumen_abastecimiento` AS SELECT 
 1 AS `orden_id`,
 1 AS `proveedor`,
 1 AS `producto`,
 1 AS `cantidad_solicitada`,
 1 AS `cantidad_recibida`,
 1 AS `cantidad_pendiente`,
 1 AS `porcentaje_cumplimiento`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_salidas_detalladas`
--

DROP TABLE IF EXISTS `vw_salidas_detalladas`;
/*!50001 DROP VIEW IF EXISTS `vw_salidas_detalladas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_salidas_detalladas` AS SELECT 
 1 AS `documento`,
 1 AS `almacen`,
 1 AS `usuario`,
 1 AS `motivo`,
 1 AS `fecha`,
 1 AS `codigo`,
 1 AS `cantidad_retirada`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_stock`
--

DROP TABLE IF EXISTS `vw_stock`;
/*!50001 DROP VIEW IF EXISTS `vw_stock`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_stock` AS SELECT 
 1 AS `almacen_id`,
 1 AS `almacen`,
 1 AS `producto_id`,
 1 AS `codigo`,
 1 AS `producto`,
 1 AS `categoria`,
 1 AS `unidad`,
 1 AS `stock`,
 1 AS `stock_minimo`,
 1 AS `stock_objetivo`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_tiendas_almacenes`
--

DROP TABLE IF EXISTS `vw_tiendas_almacenes`;
/*!50001 DROP VIEW IF EXISTS `vw_tiendas_almacenes`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_tiendas_almacenes` AS SELECT 
 1 AS `tienda_id`,
 1 AS `tienda`,
 1 AS `direccion`,
 1 AS `almacen_id`,
 1 AS `almacen`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_usuarios_roles`
--

DROP TABLE IF EXISTS `vw_usuarios_roles`;
/*!50001 DROP VIEW IF EXISTS `vw_usuarios_roles`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_usuarios_roles` AS SELECT 
 1 AS `usuario_id`,
 1 AS `nombre`,
 1 AS `correo`,
 1 AS `rol`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `web_cuenta`
--

DROP TABLE IF EXISTS `web_cuenta`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `web_cuenta` (
  `cuenta_id` int NOT NULL AUTO_INCREMENT,
  `usuario_id` int NOT NULL,
  `clave_hash` varchar(255) NOT NULL,
  `perfil` enum('admin','compras','almacen','lectura') NOT NULL DEFAULT 'lectura',
  `creado` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`cuenta_id`),
  UNIQUE KEY `usuario_id` (`usuario_id`),
  CONSTRAINT `web_cuenta_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`usuario_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping events for database 'proyecto_tailoy'
--

--
-- Dumping routines for database 'proyecto_tailoy'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_actualizar_proveedor` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_actualizar_proveedor`(IN p_id INT, IN p_telefono VARCHAR(30), IN p_correo VARCHAR(150))
BEGIN
    UPDATE proveedor SET telefono=p_telefono, correo=p_correo WHERE proveedor_id=p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_actualizar_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_actualizar_usuario`(IN p_id INT, IN p_nombre VARCHAR(120), IN p_correo VARCHAR(150), IN p_rol INT)
BEGIN
    UPDATE usuario SET nombre=p_nombre, correo=p_correo, rol_id=p_rol WHERE usuario_id=p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_buscar_producto` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_buscar_producto`(IN p_nombre VARCHAR(150))
BEGIN
    SELECT * FROM producto WHERE nombre LIKE CONCAT('%',p_nombre,'%');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_configurar_stock` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_configurar_stock`(IN pa INT,IN pp INT,IN minimo DECIMAL(12,2),IN objetivo DECIMAL(12,2))
BEGIN
 IF minimo IS NULL OR objetivo IS NULL OR minimo<0 OR objetivo<minimo THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Niveles invalidos'; END IF;
 INSERT INTO inventario(almacen_id,producto_id,stock_minimo,stock_objetivo) VALUES(pa,pp,minimo,objetivo)
 ON DUPLICATE KEY UPDATE stock_minimo=minimo,stock_objetivo=objetivo;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_consultar_stock` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_consultar_stock`(IN p_almacen INT, IN p_producto INT, OUT p_stock DECIMAL(12,2))
BEGIN
    SELECT MAX(stock) INTO p_stock FROM inventario WHERE almacen_id=p_almacen AND producto_id=p_producto;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_crear_orden` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_crear_orden`(IN pp INT,IN pa INT,IN pu INT,IN lineas JSON)
BEGIN
 DECLARE vo INT; DECLARE n INT; DECLARE nd INT; DECLARE malos INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
 START TRANSACTION;
 IF lineas IS NULL OR JSON_TYPE(lineas)<>'ARRAY' OR JSON_LENGTH(lineas)=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Arreglo de lineas requerido'; END IF;
 IF NOT EXISTS(SELECT 1 FROM usuario WHERE usuario_id=pu AND activo=TRUE) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Usuario inactivo o inexistente'; END IF;
 SELECT COUNT(*),COUNT(DISTINCT j.producto_id),COALESCE(SUM(CASE WHEN p.producto_id IS NULL OR p.activo=FALSE OR pr.producto_id IS NULL OR j.cantidad IS NULL OR j.cantidad<=0 OR j.costo IS NULL OR j.costo<0 THEN 1 ELSE 0 END),0) INTO n,nd,malos
 FROM JSON_TABLE(lineas,'$[*]' COLUMNS(producto_id INT PATH '$.producto_id' ERROR ON EMPTY ERROR ON ERROR,cantidad DECIMAL(12,2) PATH '$.cantidad' ERROR ON EMPTY ERROR ON ERROR,costo DECIMAL(12,2) PATH '$.costo' ERROR ON EMPTY ERROR ON ERROR)) j
 LEFT JOIN producto p ON p.producto_id=j.producto_id LEFT JOIN producto_proveedor pr ON pr.producto_id=j.producto_id AND pr.proveedor_id=pp;
 IF n<>nd OR malos>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Productos repetidos, no ofrecidos o cantidades invalidas'; END IF;
 INSERT INTO orden_compra(proveedor_id,almacen_id,usuario_id) VALUES(pp,pa,pu);
 SET vo=LAST_INSERT_ID();
 INSERT INTO detalle_orden(orden_id,producto_id,cantidad,costo_unitario)
 SELECT vo,j.producto_id,j.cantidad,j.costo FROM JSON_TABLE(lineas,'$[*]' COLUMNS(producto_id INT PATH '$.producto_id',cantidad DECIMAL(12,2) PATH '$.cantidad',costo DECIMAL(12,2) PATH '$.costo')) j;
 COMMIT;
 SELECT vo AS orden_generada;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_desactivar_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_desactivar_usuario`(IN p_id INT)
BEGIN
    UPDATE usuario SET activo=0 WHERE usuario_id=p_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_emitir_orden` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_emitir_orden`(IN po INT)
BEGIN
 DECLARE ve VARCHAR(15) DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
 START TRANSACTION;
 SELECT estado INTO ve FROM orden_compra WHERE orden_id=po FOR UPDATE;
 IF ve IS NULL OR ve<>'BORRADOR' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Orden inexistente o no borrador'; END IF;
 IF NOT EXISTS(SELECT 1 FROM detalle_orden WHERE orden_id=po) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Orden vacia'; END IF;
 IF EXISTS(SELECT 1 FROM detalle_orden d JOIN orden_compra oc ON oc.orden_id=d.orden_id LEFT JOIN producto_proveedor pp ON pp.producto_id=d.producto_id AND pp.proveedor_id=oc.proveedor_id JOIN producto p ON p.producto_id=d.producto_id WHERE d.orden_id=po AND (pp.producto_id IS NULL OR p.activo=FALSE)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Producto inactivo o no ofrecido'; END IF;
 UPDATE orden_compra SET estado='EMITIDA' WHERE orden_id=po;
 COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_proveedores_producto` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_proveedores_producto`(IN p_producto INT)
BEGIN
    SELECT pr.proveedor_id, pr.nombre AS proveedor, pp.costo_referencial
    FROM producto_proveedor pp JOIN proveedor pr ON pp.proveedor_id=pr.proveedor_id
    WHERE pp.producto_id=p_producto ORDER BY pp.costo_referencial;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_recibir` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_recibir`(IN po INT,IN pu INT,IN doc VARCHAR(60),IN lineas JSON)
BEGIN
 DECLARE ve VARCHAR(15) DEFAULT NULL; DECLARE vr INT; DECLARE n INT; DECLARE nd INT; DECLARE malos INT; DECLARE pendientes INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
 START TRANSACTION;
 IF lineas IS NULL OR JSON_TYPE(lineas)<>'ARRAY' OR JSON_LENGTH(lineas)=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Arreglo de lineas requerido'; END IF;
 IF doc IS NULL OR TRIM(doc)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Documento requerido'; END IF;
 IF NOT EXISTS(SELECT 1 FROM usuario WHERE usuario_id=pu AND activo=TRUE) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Usuario inactivo o inexistente'; END IF;
 SELECT estado INTO ve FROM orden_compra WHERE orden_id=po FOR UPDATE;
 IF ve IS NULL OR ve NOT IN('EMITIDA','PARCIAL') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Orden no admite recepcion'; END IF;
 SELECT COUNT(*),COUNT(DISTINCT j.detalle_id),COALESCE(SUM(CASE WHEN d.detalle_orden_id IS NULL OR j.cantidad IS NULL OR j.cantidad<=0 THEN 1 ELSE 0 END),0) INTO n,nd,malos
 FROM JSON_TABLE(lineas,'$[*]' COLUMNS(detalle_id INT PATH '$.detalle_id' ERROR ON EMPTY ERROR ON ERROR,cantidad DECIMAL(12,2) PATH '$.cantidad' ERROR ON EMPTY ERROR ON ERROR)) j
 LEFT JOIN detalle_orden d ON d.detalle_orden_id=j.detalle_id AND d.orden_id=po;
 IF n<>nd OR malos>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lineas repetidas, ajenas o cantidades invalidas'; END IF;
 SELECT COUNT(*) INTO malos FROM JSON_TABLE(lineas,'$[*]' COLUMNS(detalle_id INT PATH '$.detalle_id',cantidad DECIMAL(12,2) PATH '$.cantidad')) j JOIN detalle_orden d ON d.detalle_orden_id=j.detalle_id
 WHERE j.cantidad>d.cantidad-COALESCE((SELECT SUM(dr.cantidad) FROM detalle_recepcion dr WHERE dr.detalle_orden_id=d.detalle_orden_id),0);
 IF malos>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cantidad supera pendiente'; END IF;
 INSERT INTO recepcion(orden_id,usuario_id,documento) VALUES(po,pu,doc); SET vr=LAST_INSERT_ID();
 INSERT INTO detalle_recepcion(recepcion_id,detalle_orden_id,cantidad)
 SELECT vr,j.detalle_id,j.cantidad FROM JSON_TABLE(lineas,'$[*]' COLUMNS(detalle_id INT PATH '$.detalle_id',cantidad DECIMAL(12,2) PATH '$.cantidad')) j ORDER BY j.detalle_id;
 SELECT COUNT(*) INTO pendientes FROM detalle_orden d WHERE d.orden_id=po AND d.cantidad>COALESCE((SELECT SUM(dr.cantidad) FROM detalle_recepcion dr WHERE dr.detalle_orden_id=d.detalle_orden_id),0);
 UPDATE orden_compra SET estado=IF(pendientes=0,'RECIBIDA','PARCIAL') WHERE orden_id=po;
 COMMIT;
 SELECT vr AS recepcion_generada;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_almacen` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_almacen`(IN p_tienda INT, IN p_nombre VARCHAR(100))
BEGIN
    IF EXISTS (SELECT 1 FROM almacen WHERE tienda_id=p_tienda AND nombre=p_nombre) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El almacen ya existe';
    ELSE
        INSERT INTO almacen(tienda_id,nombre) VALUES(p_tienda,p_nombre);
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_categoria` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_categoria`(IN p_nombre VARCHAR(80))
BEGIN
    IF EXISTS (SELECT 1 FROM categoria WHERE nombre=p_nombre) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La categoria ya existe';
    ELSE
        INSERT INTO categoria(nombre) VALUES(p_nombre);
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_marca` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_marca`(IN p_nombre VARCHAR(80))
BEGIN
    IF EXISTS (SELECT 1 FROM marca WHERE nombre=p_nombre) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La marca ya existe';
    ELSE
        INSERT INTO marca(nombre) VALUES(p_nombre);
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_producto` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_producto`(IN p_codigo VARCHAR(30), IN p_nombre VARCHAR(150), IN p_categoria INT, IN p_marca INT, IN p_unidad INT, IN p_activo TINYINT)
BEGIN
    INSERT INTO producto(codigo,nombre,categoria_id,marca_id,unidad_id,activo)
    VALUES(p_codigo,p_nombre,p_categoria,p_marca,p_unidad,p_activo);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_producto_proveedor` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_producto_proveedor`(IN p_producto INT, IN p_proveedor INT, IN p_costo DECIMAL(12,2))
BEGIN
    IF p_costo < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El costo no puede ser negativo';
    ELSE
        INSERT INTO producto_proveedor(producto_id,proveedor_id,costo_referencial) VALUES(p_producto,p_proveedor,p_costo);
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_proveedor` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_proveedor`(IN p_documento VARCHAR(20), IN p_nombre VARCHAR(150), IN p_telefono VARCHAR(30), IN p_correo VARCHAR(150))
BEGIN
    IF EXISTS (SELECT 1 FROM proveedor WHERE documento=p_documento) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='El proveedor ya existe';
    ELSE
        INSERT INTO proveedor(documento,nombre,telefono,correo) VALUES(p_documento,p_nombre,p_telefono,p_correo);
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_tienda` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_tienda`(
    IN p_nombre VARCHAR(100),
    IN p_direccion VARCHAR(200)
)
BEGIN
    INSERT INTO tienda(nombre, direccion)
    VALUES(p_nombre, p_direccion);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_unidad` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_unidad`(IN p_nombre VARCHAR(50), IN p_abrev VARCHAR(10))
BEGIN
    INSERT INTO unidad(nombre,abreviatura) VALUES(p_nombre,p_abrev);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_usuario`(IN p_nombre VARCHAR(120), IN p_correo VARCHAR(150), IN p_rol INT, IN p_activo TINYINT)
BEGIN
    INSERT INTO usuario(nombre,correo,rol_id,activo) VALUES(p_nombre,p_correo,p_rol,p_activo);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_trimestral_abastecimiento` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_trimestral_abastecimiento`(IN p_anio INT)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_salida` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_salida`(IN pa INT,IN pu INT,IN pm INT,IN doc VARCHAR(60),IN lineas JSON)
BEGIN
 DECLARE vs INT; DECLARE n INT; DECLARE nd INT; DECLARE malos INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
 START TRANSACTION;
 IF lineas IS NULL OR JSON_TYPE(lineas)<>'ARRAY' OR JSON_LENGTH(lineas)=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Arreglo de productos requerido'; END IF;
 IF doc IS NULL OR TRIM(doc)='' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Documento requerido'; END IF;
 IF NOT EXISTS(SELECT 1 FROM usuario WHERE usuario_id=pu AND activo=TRUE) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Usuario inactivo o inexistente'; END IF;
 SELECT COUNT(*),COUNT(DISTINCT j.producto_id),COALESCE(SUM(CASE WHEN p.producto_id IS NULL OR p.activo=FALSE OR j.cantidad IS NULL OR j.cantidad<=0 THEN 1 ELSE 0 END),0) INTO n,nd,malos
 FROM JSON_TABLE(lineas,'$[*]' COLUMNS(producto_id INT PATH '$.producto_id' ERROR ON EMPTY ERROR ON ERROR,cantidad DECIMAL(12,2) PATH '$.cantidad' ERROR ON EMPTY ERROR ON ERROR)) j LEFT JOIN producto p ON p.producto_id=j.producto_id;
 IF n<>nd OR malos>0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Productos repetidos o cantidades invalidas'; END IF;
 INSERT INTO salida(almacen_id,usuario_id,motivo_id,documento) VALUES(pa,pu,pm,doc); SET vs=LAST_INSERT_ID();
 INSERT INTO detalle_salida(salida_id,producto_id,cantidad)
 SELECT vs,j.producto_id,j.cantidad FROM JSON_TABLE(lineas,'$[*]' COLUMNS(producto_id INT PATH '$.producto_id',cantidad DECIMAL(12,2) PATH '$.cantidad')) j ORDER BY j.producto_id;
 COMMIT;
 SELECT vs AS salida_generada;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_total_orden` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_total_orden`(IN p_orden INT, OUT p_total DECIMAL(16,2))
BEGIN
    SELECT COALESCE(SUM(cantidad*costo_unitario),0) INTO p_total FROM detalle_orden WHERE orden_id=p_orden;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `proyecto_tailoy`
--

USE `proyecto_tailoy`;

--
-- Final view structure for view `vw_bi_abc`
--

/*!50001 DROP VIEW IF EXISTS `vw_bi_abc`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_bi_abc` AS with `consumo` as (select `s`.`almacen_id` AS `almacen_id`,`ds`.`producto_id` AS `producto_id`,`p`.`nombre` AS `producto`,sum((`ds`.`cantidad` * `d`.`costo_referencial`)) AS `valor_referencial` from ((((`salida` `s` join `detalle_salida` `ds` on((`ds`.`salida_id` = `s`.`salida_id`))) join `producto` `p` on((`p`.`producto_id` = `ds`.`producto_id`))) join (select `producto_proveedor`.`producto_id` AS `producto_id`,min(`producto_proveedor`.`costo_referencial`) AS `costo_referencial` from `producto_proveedor` group by `producto_proveedor`.`producto_id`) `d` on((`d`.`producto_id` = `ds`.`producto_id`))) join `motivo_salida` `ms` on((`ms`.`motivo_id` = `s`.`motivo_id`))) where (`ms`.`nombre` = 'Reposicion a ventas') group by `s`.`almacen_id`,`ds`.`producto_id`,`p`.`nombre`), `acumulado` as (select `consumo`.`almacen_id` AS `almacen_id`,`consumo`.`producto_id` AS `producto_id`,`consumo`.`producto` AS `producto`,`consumo`.`valor_referencial` AS `valor_referencial`,sum(`consumo`.`valor_referencial`) OVER (PARTITION BY `consumo`.`almacen_id` ORDER BY `consumo`.`valor_referencial` desc,`consumo`.`producto_id` ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)  AS `acumulado`,sum(`consumo`.`valor_referencial`) OVER (PARTITION BY `consumo`.`almacen_id` )  AS `total` from `consumo`) select `acumulado`.`almacen_id` AS `almacen_id`,`acumulado`.`producto_id` AS `producto_id`,`acumulado`.`producto` AS `producto`,`acumulado`.`valor_referencial` AS `valor_referencial`,round(((100 * `acumulado`.`acumulado`) / nullif(`acumulado`.`total`,0)),2) AS `porcentaje_acumulado`,(case when (`acumulado`.`total` = 0) then 'SIN VALOR' when (((100 * (`acumulado`.`acumulado` - `acumulado`.`valor_referencial`)) / `acumulado`.`total`) < 80) then 'A' when (((100 * (`acumulado`.`acumulado` - `acumulado`.`valor_referencial`)) / `acumulado`.`total`) < 95) then 'B' else 'C' end) AS `clase` from `acumulado` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_catalogo_productos`
--

/*!50001 DROP VIEW IF EXISTS `vw_catalogo_productos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_catalogo_productos` AS select `p`.`codigo` AS `codigo`,`p`.`nombre` AS `producto`,`c`.`nombre` AS `categoria`,`m`.`nombre` AS `marca`,`u`.`nombre` AS `unidad`,`p`.`activo` AS `estado` from (((`producto` `p` join `categoria` `c` on((`p`.`categoria_id` = `c`.`categoria_id`))) join `marca` `m` on((`p`.`marca_id` = `m`.`marca_id`))) join `unidad` `u` on((`p`.`unidad_id` = `u`.`unidad_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_comparacion_costos`
--

/*!50001 DROP VIEW IF EXISTS `vw_comparacion_costos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_comparacion_costos` AS select `p`.`codigo` AS `codigo`,`p`.`nombre` AS `producto`,count(`pp`.`proveedor_id`) AS `cantidad_proveedores`,min(`pp`.`costo_referencial`) AS `costo_minimo`,max(`pp`.`costo_referencial`) AS `costo_maximo`,round(avg(`pp`.`costo_referencial`),2) AS `costo_promedio` from (`producto` `p` left join `producto_proveedor` `pp` on((`p`.`producto_id` = `pp`.`producto_id`))) group by `p`.`producto_id`,`p`.`codigo`,`p`.`nombre` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_conciliacion`
--

/*!50001 DROP VIEW IF EXISTS `vw_conciliacion`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_conciliacion` AS select `i`.`almacen_id` AS `almacen_id`,`i`.`producto_id` AS `producto_id`,`i`.`stock` AS `stock`,coalesce(`k`.`saldo`,0) AS `saldo_movimientos`,(`i`.`stock` - coalesce(`k`.`saldo`,0)) AS `diferencia` from (`inventario` `i` left join (select `vw_kardex`.`almacen_id` AS `almacen_id`,`vw_kardex`.`producto_id` AS `producto_id`,sum(`vw_kardex`.`cantidad_neta`) AS `saldo` from `vw_kardex` group by `vw_kardex`.`almacen_id`,`vw_kardex`.`producto_id`) `k` on(((`k`.`almacen_id` = `i`.`almacen_id`) and (`k`.`producto_id` = `i`.`producto_id`)))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_consumo_mensual`
--

/*!50001 DROP VIEW IF EXISTS `vw_consumo_mensual`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_consumo_mensual` AS select date_format(`s`.`fecha`,'%Y-%m') AS `periodo`,`s`.`almacen_id` AS `almacen_id`,`ds`.`producto_id` AS `producto_id`,`p`.`nombre` AS `producto`,`u`.`abreviatura` AS `unidad`,`ms`.`nombre` AS `motivo`,sum(`ds`.`cantidad`) AS `cantidad_salida` from ((((`salida` `s` join `detalle_salida` `ds` on((`ds`.`salida_id` = `s`.`salida_id`))) join `producto` `p` on((`p`.`producto_id` = `ds`.`producto_id`))) join `unidad` `u` on((`u`.`unidad_id` = `p`.`unidad_id`))) join `motivo_salida` `ms` on((`ms`.`motivo_id` = `s`.`motivo_id`))) group by date_format(`s`.`fecha`,'%Y-%m'),`s`.`almacen_id`,`ds`.`producto_id`,`p`.`nombre`,`u`.`abreviatura`,`ms`.`nombre` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_detalle_compras`
--

/*!50001 DROP VIEW IF EXISTS `vw_detalle_compras`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_detalle_compras` AS select `d`.`orden_id` AS `orden_id`,`p`.`codigo` AS `codigo`,`p`.`nombre` AS `producto`,`d`.`cantidad` AS `cantidad_solicitada`,`d`.`costo_unitario` AS `costo_unitario`,(`d`.`cantidad` * `d`.`costo_unitario`) AS `importe_parcial` from (`detalle_orden` `d` join `producto` `p` on((`d`.`producto_id` = `p`.`producto_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_detalle_recepciones`
--

/*!50001 DROP VIEW IF EXISTS `vw_detalle_recepciones`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_detalle_recepciones` AS select `r`.`documento` AS `documento`,`p`.`codigo` AS `codigo`,`p`.`nombre` AS `producto`,`dr`.`cantidad` AS `cantidad_recibida`,`d`.`costo_unitario` AS `costo_unitario`,(`dr`.`cantidad` * `d`.`costo_unitario`) AS `importe_recibido` from (((`detalle_recepcion` `dr` join `recepcion` `r` on((`dr`.`recepcion_id` = `r`.`recepcion_id`))) join `detalle_orden` `d` on((`dr`.`detalle_orden_id` = `d`.`detalle_orden_id`))) join `producto` `p` on((`d`.`producto_id` = `p`.`producto_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_importe_ordenes`
--

/*!50001 DROP VIEW IF EXISTS `vw_importe_ordenes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_importe_ordenes` AS select `oc`.`orden_id` AS `orden_id`,`pr`.`nombre` AS `proveedor`,`oc`.`fecha` AS `fecha`,`oc`.`estado` AS `estado`,count(`d`.`detalle_orden_id`) AS `cantidad_lineas`,coalesce(sum((`d`.`cantidad` * `d`.`costo_unitario`)),0) AS `importe_total` from ((`orden_compra` `oc` join `proveedor` `pr` on((`oc`.`proveedor_id` = `pr`.`proveedor_id`))) left join `detalle_orden` `d` on((`oc`.`orden_id` = `d`.`orden_id`))) group by `oc`.`orden_id`,`pr`.`nombre`,`oc`.`fecha`,`oc`.`estado` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_indicadores_almacen`
--

/*!50001 DROP VIEW IF EXISTS `vw_indicadores_almacen`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_indicadores_almacen` AS select `a`.`almacen_id` AS `almacen_id`,`a`.`nombre` AS `almacen`,count(`i`.`producto_id`) AS `productos_configurados`,sum((case when (`i`.`stock` = 0) then 1 else 0 end)) AS `productos_sin_stock`,sum((case when ((`i`.`stock` > 0) and (`i`.`stock` <= `i`.`stock_minimo`)) then 1 else 0 end)) AS `productos_criticos`,sum((case when (`i`.`stock` <= `i`.`stock_minimo`) then 1 else 0 end)) AS `productos_reposicion` from (`almacen` `a` left join `inventario` `i` on((`a`.`almacen_id` = `i`.`almacen_id`))) group by `a`.`almacen_id`,`a`.`nombre` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_inventario_valorizado`
--

/*!50001 DROP VIEW IF EXISTS `vw_inventario_valorizado`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_inventario_valorizado` AS select `a`.`nombre` AS `almacen`,`p`.`nombre` AS `producto`,`i`.`stock` AS `stock_actual`,min(`pp`.`costo_referencial`) AS `costo_minimo`,(`i`.`stock` * min(`pp`.`costo_referencial`)) AS `importe`,(case when (count(`pp`.`proveedor_id`) = 0) then 'SIN COSTO DISPONIBLE' else 'COSTO DISPONIBLE' end) AS `estado_costo` from (((`inventario` `i` join `almacen` `a` on((`i`.`almacen_id` = `a`.`almacen_id`))) join `producto` `p` on((`i`.`producto_id` = `p`.`producto_id`))) left join `producto_proveedor` `pp` on((`p`.`producto_id` = `pp`.`producto_id`))) group by `i`.`almacen_id`,`i`.`producto_id`,`a`.`nombre`,`p`.`nombre`,`i`.`stock` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_kardex`
--

/*!50001 DROP VIEW IF EXISTS `vw_kardex`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_kardex` AS select `m`.`movimiento_id` AS `movimiento_id`,`m`.`fecha` AS `fecha`,`oc`.`almacen_id` AS `almacen_id`,`d`.`producto_id` AS `producto_id`,'ENTRADA' AS `tipo`,`dr`.`cantidad` AS `cantidad`,`dr`.`cantidad` AS `cantidad_neta`,`r`.`documento` AS `documento`,`r`.`usuario_id` AS `usuario_id` from ((((`movimiento` `m` join `detalle_recepcion` `dr` on((`dr`.`detalle_recepcion_id` = `m`.`detalle_recepcion_id`))) join `recepcion` `r` on((`r`.`recepcion_id` = `dr`.`recepcion_id`))) join `orden_compra` `oc` on((`oc`.`orden_id` = `r`.`orden_id`))) join `detalle_orden` `d` on((`d`.`detalle_orden_id` = `dr`.`detalle_orden_id`))) union all select `m`.`movimiento_id` AS `movimiento_id`,`m`.`fecha` AS `fecha`,`s`.`almacen_id` AS `almacen_id`,`ds`.`producto_id` AS `producto_id`,'SALIDA' AS `SALIDA`,`ds`.`cantidad` AS `cantidad`,-(`ds`.`cantidad`) AS `-ds.cantidad`,`s`.`documento` AS `documento`,`s`.`usuario_id` AS `usuario_id` from ((`movimiento` `m` join `detalle_salida` `ds` on((`ds`.`detalle_salida_id` = `m`.`detalle_salida_id`))) join `salida` `s` on((`s`.`salida_id` = `ds`.`salida_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_ordenes_completas`
--

/*!50001 DROP VIEW IF EXISTS `vw_ordenes_completas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_ordenes_completas` AS select `oc`.`orden_id` AS `orden_id`,`pr`.`nombre` AS `proveedor`,`a`.`nombre` AS `almacen`,`u`.`nombre` AS `usuario`,`oc`.`fecha` AS `fecha`,`oc`.`estado` AS `estado` from (((`orden_compra` `oc` join `proveedor` `pr` on((`oc`.`proveedor_id` = `pr`.`proveedor_id`))) join `almacen` `a` on((`oc`.`almacen_id` = `a`.`almacen_id`))) join `usuario` `u` on((`oc`.`usuario_id` = `u`.`usuario_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_pendiente_compra`
--

/*!50001 DROP VIEW IF EXISTS `vw_pendiente_compra`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_pendiente_compra` AS select `oc`.`orden_id` AS `orden_id`,`oc`.`estado` AS `estado`,`oc`.`proveedor_id` AS `proveedor_id`,`oc`.`almacen_id` AS `almacen_id`,`d`.`detalle_orden_id` AS `detalle_orden_id`,`d`.`producto_id` AS `producto_id`,`p`.`nombre` AS `producto`,`d`.`cantidad` AS `solicitado`,coalesce(`r`.`recibido`,0) AS `recibido`,(`d`.`cantidad` - coalesce(`r`.`recibido`,0)) AS `pendiente` from (((`orden_compra` `oc` join `detalle_orden` `d` on((`d`.`orden_id` = `oc`.`orden_id`))) join `producto` `p` on((`p`.`producto_id` = `d`.`producto_id`))) left join (select `detalle_recepcion`.`detalle_orden_id` AS `detalle_orden_id`,sum(`detalle_recepcion`.`cantidad`) AS `recibido` from `detalle_recepcion` group by `detalle_recepcion`.`detalle_orden_id`) `r` on((`r`.`detalle_orden_id` = `d`.`detalle_orden_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_productos_activos`
--

/*!50001 DROP VIEW IF EXISTS `vw_productos_activos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_productos_activos` AS select `vw_catalogo_productos`.`codigo` AS `codigo`,`vw_catalogo_productos`.`producto` AS `producto`,`vw_catalogo_productos`.`categoria` AS `categoria`,`vw_catalogo_productos`.`marca` AS `marca`,`vw_catalogo_productos`.`unidad` AS `unidad`,`vw_catalogo_productos`.`estado` AS `estado` from `vw_catalogo_productos` where (`vw_catalogo_productos`.`estado` = 1) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_proveedores_productos`
--

/*!50001 DROP VIEW IF EXISTS `vw_proveedores_productos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_proveedores_productos` AS select `pr`.`documento` AS `documento`,`pr`.`nombre` AS `proveedor`,`p`.`codigo` AS `codigo`,`p`.`nombre` AS `producto`,`pp`.`costo_referencial` AS `costo_referencial` from ((`producto_proveedor` `pp` join `proveedor` `pr` on((`pp`.`proveedor_id` = `pr`.`proveedor_id`))) join `producto` `p` on((`pp`.`producto_id` = `p`.`producto_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_recepciones_proveedores`
--

/*!50001 DROP VIEW IF EXISTS `vw_recepciones_proveedores`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_recepciones_proveedores` AS select `r`.`recepcion_id` AS `recepcion_id`,`oc`.`orden_id` AS `orden_id`,`pr`.`nombre` AS `proveedor`,`r`.`documento` AS `documento`,`r`.`fecha` AS `fecha`,`u`.`nombre` AS `usuario` from (((`recepcion` `r` join `orden_compra` `oc` on((`r`.`orden_id` = `oc`.`orden_id`))) join `proveedor` `pr` on((`oc`.`proveedor_id` = `pr`.`proveedor_id`))) join `usuario` `u` on((`r`.`usuario_id` = `u`.`usuario_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_reposicion`
--

/*!50001 DROP VIEW IF EXISTS `vw_reposicion`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_reposicion` AS select `vw_stock`.`almacen_id` AS `almacen_id`,`vw_stock`.`almacen` AS `almacen`,`vw_stock`.`producto_id` AS `producto_id`,`vw_stock`.`codigo` AS `codigo`,`vw_stock`.`producto` AS `producto`,`vw_stock`.`categoria` AS `categoria`,`vw_stock`.`unidad` AS `unidad`,`vw_stock`.`stock` AS `stock`,`vw_stock`.`stock_minimo` AS `stock_minimo`,`vw_stock`.`stock_objetivo` AS `stock_objetivo`,greatest((`vw_stock`.`stock_objetivo` - `vw_stock`.`stock`),0) AS `cantidad_sugerida` from `vw_stock` where (`vw_stock`.`stock` <= `vw_stock`.`stock_minimo`) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_resumen_abastecimiento`
--

/*!50001 DROP VIEW IF EXISTS `vw_resumen_abastecimiento`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_resumen_abastecimiento` AS select `oc`.`orden_id` AS `orden_id`,`pr`.`nombre` AS `proveedor`,`p`.`nombre` AS `producto`,`d`.`cantidad` AS `cantidad_solicitada`,coalesce(sum(`dr`.`cantidad`),0) AS `cantidad_recibida`,(`d`.`cantidad` - coalesce(sum(`dr`.`cantidad`),0)) AS `cantidad_pendiente`,round(((coalesce(sum(`dr`.`cantidad`),0) / nullif(`d`.`cantidad`,0)) * 100),2) AS `porcentaje_cumplimiento` from ((((`orden_compra` `oc` join `proveedor` `pr` on((`oc`.`proveedor_id` = `pr`.`proveedor_id`))) join `detalle_orden` `d` on((`oc`.`orden_id` = `d`.`orden_id`))) join `producto` `p` on((`d`.`producto_id` = `p`.`producto_id`))) left join `detalle_recepcion` `dr` on((`d`.`detalle_orden_id` = `dr`.`detalle_orden_id`))) group by `oc`.`orden_id`,`pr`.`nombre`,`d`.`detalle_orden_id`,`p`.`nombre`,`d`.`cantidad` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_salidas_detalladas`
--

/*!50001 DROP VIEW IF EXISTS `vw_salidas_detalladas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_salidas_detalladas` AS select `s`.`documento` AS `documento`,`a`.`nombre` AS `almacen`,`u`.`nombre` AS `usuario`,`ms`.`nombre` AS `motivo`,`s`.`fecha` AS `fecha`,`p`.`codigo` AS `codigo`,`ds`.`cantidad` AS `cantidad_retirada` from (((((`salida` `s` join `almacen` `a` on((`s`.`almacen_id` = `a`.`almacen_id`))) join `usuario` `u` on((`s`.`usuario_id` = `u`.`usuario_id`))) join `motivo_salida` `ms` on((`s`.`motivo_id` = `ms`.`motivo_id`))) join `detalle_salida` `ds` on((`s`.`salida_id` = `ds`.`salida_id`))) join `producto` `p` on((`ds`.`producto_id` = `p`.`producto_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_stock`
--

/*!50001 DROP VIEW IF EXISTS `vw_stock`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_stock` AS select `a`.`almacen_id` AS `almacen_id`,`a`.`nombre` AS `almacen`,`p`.`producto_id` AS `producto_id`,`p`.`codigo` AS `codigo`,`p`.`nombre` AS `producto`,`c`.`nombre` AS `categoria`,`u`.`abreviatura` AS `unidad`,`i`.`stock` AS `stock`,`i`.`stock_minimo` AS `stock_minimo`,`i`.`stock_objetivo` AS `stock_objetivo` from ((((`inventario` `i` join `almacen` `a` on((`a`.`almacen_id` = `i`.`almacen_id`))) join `producto` `p` on((`p`.`producto_id` = `i`.`producto_id`))) join `categoria` `c` on((`c`.`categoria_id` = `p`.`categoria_id`))) join `unidad` `u` on((`u`.`unidad_id` = `p`.`unidad_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_tiendas_almacenes`
--

/*!50001 DROP VIEW IF EXISTS `vw_tiendas_almacenes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_tiendas_almacenes` AS select `t`.`tienda_id` AS `tienda_id`,`t`.`nombre` AS `tienda`,`t`.`direccion` AS `direccion`,`a`.`almacen_id` AS `almacen_id`,`a`.`nombre` AS `almacen` from (`tienda` `t` left join `almacen` `a` on((`t`.`tienda_id` = `a`.`tienda_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_usuarios_roles`
--

/*!50001 DROP VIEW IF EXISTS `vw_usuarios_roles`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_usuarios_roles` AS select `u`.`usuario_id` AS `usuario_id`,`u`.`nombre` AS `nombre`,`u`.`correo` AS `correo`,`r`.`nombre` AS `rol`,`u`.`activo` AS `estado` from (`usuario` `u` join `rol` `r` on((`u`.`rol_id` = `r`.`rol_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-05 19:35:58
