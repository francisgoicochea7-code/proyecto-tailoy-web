const express = require('express');
const bcrypt = require('bcryptjs');
const { query, callProcedure, formatDbError } = require('../db');

const router = express.Router();

const asyncHandler = (fn) => (req, res, next) =>
  Promise.resolve(fn(req, res, next)).catch((err) => {
    const { status, message } = formatDbError(err);
    res.status(status).json({ ok: false, error: message });
  });

// --- Salud y estado de conexión MySQL ---
router.get('/health', asyncHandler(async (_req, res) => {
  const [info] = await query('SELECT DATABASE() AS db, VERSION() AS version, NOW() AS server_time');
  res.json({ ok: true, ...info });
}));

// --- Catálogos maestros para formularios y filtros ---
router.get('/meta', asyncHandler(async (_req, res) => {
  const [
    tiendas,
    almacenes,
    categorias,
    marcas,
    unidades,
    motivos,
    roles,
    usuarios,
    proveedores,
    productos
  ] = await Promise.all([
    query('SELECT * FROM tienda ORDER BY nombre'),
    query('SELECT a.*, t.nombre AS tienda FROM almacen a JOIN tienda t ON t.tienda_id = a.tienda_id ORDER BY t.nombre, a.nombre'),
    query('SELECT * FROM categoria ORDER BY nombre'),
    query('SELECT * FROM marca ORDER BY nombre'),
    query('SELECT * FROM unidad ORDER BY nombre'),
    query('SELECT * FROM motivo_salida ORDER BY nombre'),
    query('SELECT * FROM rol ORDER BY rol_id'),
    query('SELECT u.usuario_id, u.nombre, u.correo, u.activo, u.rol_id, r.nombre AS rol, wc.perfil FROM usuario u JOIN rol r ON r.rol_id = u.rol_id LEFT JOIN web_cuenta wc ON wc.usuario_id = u.usuario_id ORDER BY u.usuario_id'),
    query('SELECT * FROM proveedor ORDER BY nombre'),
    query('SELECT p.*, c.nombre AS categoria, m.nombre AS marca, un.nombre AS unidad, un.abreviatura FROM producto p JOIN categoria c ON c.categoria_id = p.categoria_id JOIN marca m ON m.marca_id = p.marca_id JOIN unidad un ON un.unidad_id = p.unidad_id ORDER BY p.nombre')
  ]);

  res.json({
    ok: true,
    tiendas,
    almacenes,
    categorias,
    marcas,
    unidades,
    motivos,
    roles,
    usuarios,
    proveedores,
    productos
  });
}));

// --- Dashboard & BI ---
router.get('/dashboard', asyncHandler(async (_req, res) => {
  const [
    indicadoresAlmacen,
    valorizacion,
    reposicion,
    abc,
    consumoMensual,
    conciliacion,
    ordenesEstado,
    movimientosRecientes,
    totals
  ] = await Promise.all([
    query('SELECT * FROM vw_indicadores_almacen ORDER BY almacen_id'),
    query('SELECT * FROM vw_inventario_valorizado ORDER BY importe DESC'),
    query('SELECT * FROM vw_reposicion ORDER BY cantidad_sugerida DESC'),
    query('SELECT * FROM vw_bi_abc ORDER BY almacen_id, porcentaje_acumulado'),
    query('SELECT * FROM vw_consumo_mensual ORDER BY periodo DESC, cantidad_salida DESC'),
    query('SELECT * FROM vw_conciliacion ORDER BY almacen_id, producto_id'),
    query('SELECT estado, COUNT(*) AS total FROM orden_compra GROUP BY estado'),
    query(`
      SELECT k.movimiento_id, k.fecha, k.almacen_id, a.nombre AS almacen,
             k.producto_id, p.codigo, p.nombre AS producto,
             k.tipo, k.cantidad, k.cantidad_neta, k.documento,
             k.usuario_id, u.nombre AS usuario
      FROM vw_kardex k
      JOIN almacen a ON a.almacen_id = k.almacen_id
      JOIN producto p ON p.producto_id = k.producto_id
      JOIN usuario u ON u.usuario_id = k.usuario_id
      ORDER BY k.fecha DESC, k.movimiento_id DESC
      LIMIT 15
    `),
    query(`
      SELECT
        (SELECT COUNT(*) FROM producto WHERE activo = 1) AS productos_activos,
        (SELECT COUNT(*) FROM proveedor) AS total_proveedores,
        (SELECT COUNT(*) FROM almacen) AS total_almacenes,
        (SELECT COALESCE(SUM(importe), 0) FROM vw_inventario_valorizado) AS valor_inventario,
        (SELECT COUNT(*) FROM vw_reposicion) AS alertas_reposicion,
        (SELECT COUNT(*) FROM orden_compra WHERE estado IN ('BORRADOR','EMITIDA','PARCIAL')) AS ordenes_abiertas
    `)
  ]);

  res.json({
    ok: true,
    resumen: totals[0],
    indicadoresAlmacen,
    valorizacion,
    reposicion,
    abc,
    consumoMensual,
    conciliacion,
    ordenesEstado,
    movimientosRecientes
  });
}));

// --- Autenticación contra web_cuenta ---
router.post('/auth/login', asyncHandler(async (req, res) => {
  const { correo, password } = req.body || {};
  if (!correo || !password) {
    return res.status(400).json({ ok: false, error: 'Correo y contraseña requeridos' });
  }

  const rows = await query(`
    SELECT u.usuario_id, u.nombre, u.correo, u.activo, r.nombre AS rol,
           wc.cuenta_id, wc.clave_hash, wc.perfil
    FROM usuario u
    JOIN rol r ON r.rol_id = u.rol_id
    JOIN web_cuenta wc ON wc.usuario_id = u.usuario_id
    WHERE u.correo = ?
  `, [correo.trim()]);

  if (!rows.length) {
    return res.status(401).json({ ok: false, error: 'Cuenta web no encontrada para ese correo' });
  }
  const user = rows[0];
  if (!user.activo) {
    return res.status(403).json({ ok: false, error: 'Usuario desactivado' });
  }

  const normalizedHash = String(user.clave_hash || '').replace(/^\$2y\$/, '$2a$');
  const match = await bcrypt.compare(password, normalizedHash);
  if (!match) {
    return res.status(401).json({ ok: false, error: 'Contraseña incorrecta' });
  }

  res.json({
    ok: true,
    usuario: {
      usuario_id: user.usuario_id,
      nombre: user.nombre,
      correo: user.correo,
      rol: user.rol,
      perfil: user.perfil
    }
  });
}));

router.post('/auth/web-cuenta', asyncHandler(async (req, res) => {
  const { usuario_id, password, perfil } = req.body || {};
  if (!usuario_id || !password || !perfil) {
    return res.status(400).json({ ok: false, error: 'usuario_id, password y perfil son requeridos' });
  }
  const hash = await bcrypt.hash(password, 10);
  await query(
    `INSERT INTO web_cuenta (usuario_id, clave_hash, perfil)
     VALUES (?, ?, ?)
     ON DUPLICATE KEY UPDATE clave_hash = VALUES(clave_hash), perfil = VALUES(perfil)`,
    [Number(usuario_id), hash, perfil]
  );
  res.json({ ok: true, message: 'Cuenta web guardada correctamente' });
}));

// --- Inventario y Stock ---
router.get('/inventario', asyncHandler(async (req, res) => {
  const { almacen_id, q, solo_reposicion } = req.query;
  const conditions = [];
  const params = [];

  if (almacen_id) {
    conditions.push('s.almacen_id = ?');
    params.push(Number(almacen_id));
  }
  if (q) {
    conditions.push('(s.codigo LIKE ? OR s.producto LIKE ? OR s.categoria LIKE ?)');
    const like = `%${q.trim()}%`;
    params.push(like, like, like);
  }
  if (solo_reposicion === '1' || solo_reposicion === 'true') {
    conditions.push('s.stock <= s.stock_minimo');
  }

  const where = conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';
  const rows = await query(`
    SELECT s.*,
           GREATEST(s.stock_objetivo - s.stock, 0) AS cantidad_sugerida,
           CASE
             WHEN s.stock <= 0 THEN 'SIN_STOCK'
             WHEN s.stock <= s.stock_minimo THEN 'CRITICO'
             WHEN s.stock < s.stock_objetivo THEN 'REPOSICION'
             ELSE 'OPTIMO'
           END AS estado_stock
    FROM vw_stock s
    ${where}
    ORDER BY s.almacen, s.producto
  `, params);

  res.json({ ok: true, rows });
}));

router.post('/inventario/configurar', asyncHandler(async (req, res) => {
  const { almacen_id, producto_id, stock_minimo, stock_objetivo } = req.body || {};
  await callProcedure('CALL sp_configurar_stock(?, ?, ?, ?)', [
    Number(almacen_id),
    Number(producto_id),
    Number(stock_minimo),
    Number(stock_objetivo)
  ]);
  res.json({ ok: true, message: 'Niveles de stock actualizados' });
}));

// --- Productos y Proveedores ---
router.get('/productos', asyncHandler(async (req, res) => {
  const { q } = req.query;
  const params = [];
  let where = '';
  if (q) {
    where = 'WHERE p.codigo LIKE ? OR p.nombre LIKE ? OR c.nombre LIKE ? OR m.nombre LIKE ?';
    const like = `%${q.trim()}%`;
    params.push(like, like, like, like);
  }
  const rows = await query(`
    SELECT p.producto_id, p.codigo, p.nombre, p.activo,
           p.categoria_id, c.nombre AS categoria,
           p.marca_id, m.nombre AS marca,
           p.unidad_id, u.nombre AS unidad, u.abreviatura,
           COALESCE(cc.cantidad_proveedores, 0) AS cantidad_proveedores,
           cc.costo_minimo, cc.costo_promedio, cc.costo_maximo
    FROM producto p
    JOIN categoria c ON c.categoria_id = p.categoria_id
    JOIN marca m ON m.marca_id = p.marca_id
    JOIN unidad u ON u.unidad_id = p.unidad_id
    LEFT JOIN vw_comparacion_costos cc ON cc.codigo = p.codigo
    ${where}
    ORDER BY p.producto_id DESC
  `, params);

  res.json({ ok: true, rows });
}));

router.post('/productos', asyncHandler(async (req, res) => {
  const { codigo, nombre, categoria_id, marca_id, unidad_id, activo = 1 } = req.body || {};
  await callProcedure('CALL sp_registrar_producto(?, ?, ?, ?, ?, ?)', [
    String(codigo || '').trim(),
    String(nombre || '').trim(),
    Number(categoria_id),
    Number(marca_id),
    Number(unidad_id),
    activo ? 1 : 0
  ]);
  res.status(201).json({ ok: true, message: 'Producto registrado correctamente' });
}));

router.patch('/productos/:id/estado', asyncHandler(async (req, res) => {
  const { activo } = req.body || {};
  await query('UPDATE producto SET activo = ? WHERE producto_id = ?', [activo ? 1 : 0, Number(req.params.id)]);
  res.json({ ok: true, message: 'Estado del producto actualizado' });
}));

router.get('/productos/:id/proveedores', asyncHandler(async (req, res) => {
  const rows = await query(`
    SELECT pp.producto_id, pp.proveedor_id, pp.costo_referencial,
           pr.documento, pr.nombre AS proveedor, pr.telefono, pr.correo
    FROM producto_proveedor pp
    JOIN proveedor pr ON pr.proveedor_id = pp.proveedor_id
    WHERE pp.producto_id = ?
    ORDER BY pp.costo_referencial ASC
  `, [Number(req.params.id)]);
  res.json({ ok: true, rows });
}));

router.post('/productos/:id/proveedores', asyncHandler(async (req, res) => {
  const { proveedor_id, costo_referencial } = req.body || {};
  await callProcedure('CALL sp_registrar_producto_proveedor(?, ?, ?)', [
    Number(req.params.id),
    Number(proveedor_id),
    Number(costo_referencial)
  ]);
  res.status(201).json({ ok: true, message: 'Proveedor asignado al producto' });
}));

router.get('/proveedores', asyncHandler(async (_req, res) => {
  const rows = await query(`
    SELECT pr.*,
           COUNT(pp.producto_id) AS productos_ofrecidos
    FROM proveedor pr
    LEFT JOIN producto_proveedor pp ON pp.proveedor_id = pr.proveedor_id
    GROUP BY pr.proveedor_id
    ORDER BY pr.nombre
  `);
  res.json({ ok: true, rows });
}));

router.get('/proveedores/:id/productos', asyncHandler(async (req, res) => {
  const rows = await query(`
    SELECT pp.producto_id, p.codigo, p.nombre, u.abreviatura, pp.costo_referencial
    FROM producto_proveedor pp
    JOIN producto p ON p.producto_id = pp.producto_id
    JOIN unidad u ON u.unidad_id = p.unidad_id
    WHERE pp.proveedor_id = ? AND p.activo = 1
    ORDER BY p.nombre
  `, [Number(req.params.id)]);
  res.json({ ok: true, rows });
}));

router.post('/proveedores', asyncHandler(async (req, res) => {
  const { documento, nombre, telefono, correo } = req.body || {};
  await callProcedure('CALL sp_registrar_proveedor(?, ?, ?, ?)', [
    String(documento || '').trim(),
    String(nombre || '').trim(),
    telefono ? String(telefono).trim() : null,
    correo ? String(correo).trim() : null
  ]);
  res.status(201).json({ ok: true, message: 'Proveedor registrado' });
}));

router.put('/proveedores/:id', asyncHandler(async (req, res) => {
  const { telefono, correo } = req.body || {};
  await callProcedure('CALL sp_actualizar_proveedor(?, ?, ?)', [
    Number(req.params.id),
    telefono ? String(telefono).trim() : null,
    correo ? String(correo).trim() : null
  ]);
  res.json({ ok: true, message: 'Proveedor actualizado' });
}));

// --- Maestros auxiliares (tiendas, almacenes, categorias, marcas, unidades) ---
router.post('/maestros/:tipo', asyncHandler(async (req, res) => {
  const { tipo } = req.params;
  const b = req.body || {};
  switch (tipo) {
    case 'categoria':
      await callProcedure('CALL sp_registrar_categoria(?)', [String(b.nombre || '').trim()]);
      break;
    case 'marca':
      await callProcedure('CALL sp_registrar_marca(?)', [String(b.nombre || '').trim()]);
      break;
    case 'unidad':
      await callProcedure('CALL sp_registrar_unidad(?, ?)', [String(b.nombre || '').trim(), String(b.abreviatura || '').trim()]);
      break;
    case 'tienda':
      await callProcedure('CALL sp_registrar_tienda(?, ?)', [String(b.nombre || '').trim(), String(b.direccion || '').trim()]);
      break;
    case 'almacen':
      await callProcedure('CALL sp_registrar_almacen(?, ?)', [Number(b.tienda_id), String(b.nombre || '').trim()]);
      break;
    default:
      return res.status(400).json({ ok: false, error: 'Tipo de maestro no válido' });
  }
  res.status(201).json({ ok: true, message: `Registro de ${tipo} creado correctamente` });
}));

// --- Órdenes de Compra ---
router.get('/ordenes', asyncHandler(async (_req, res) => {
  const rows = await query(`
    SELECT oc.orden_id, oc.fecha, oc.estado,
           oc.proveedor_id, pr.nombre AS proveedor,
           oc.almacen_id, al.nombre AS almacen,
           oc.usuario_id, u.nombre AS usuario,
           COALESCE(vi.cantidad_lineas, 0) AS cantidad_lineas,
           COALESCE(vi.importe_total, 0) AS importe_total
    FROM orden_compra oc
    JOIN proveedor pr ON pr.proveedor_id = oc.proveedor_id
    JOIN almacen al ON al.almacen_id = oc.almacen_id
    JOIN usuario u ON u.usuario_id = oc.usuario_id
    LEFT JOIN vw_importe_ordenes vi ON vi.orden_id = oc.orden_id
    ORDER BY oc.orden_id DESC
  `);
  res.json({ ok: true, rows });
}));

router.get('/ordenes/:id', asyncHandler(async (req, res) => {
  const ordenId = Number(req.params.id);
  const [headerRows, lineas] = await Promise.all([
    query(`
      SELECT oc.*, pr.nombre AS proveedor, pr.documento AS proveedor_doc,
             al.nombre AS almacen, u.nombre AS usuario
      FROM orden_compra oc
      JOIN proveedor pr ON pr.proveedor_id = oc.proveedor_id
      JOIN almacen al ON al.almacen_id = oc.almacen_id
      JOIN usuario u ON u.usuario_id = oc.usuario_id
      WHERE oc.orden_id = ?
    `, [ordenId]),
    query(`
      SELECT d.detalle_orden_id, d.orden_id, d.producto_id,
             p.codigo, p.nombre AS producto, u.abreviatura,
             d.cantidad, d.costo_unitario,
             (d.cantidad * d.costo_unitario) AS importe_parcial,
             COALESCE(SUM(dr.cantidad), 0) AS recibido,
             d.cantidad - COALESCE(SUM(dr.cantidad), 0) AS pendiente
      FROM detalle_orden d
      JOIN producto p ON p.producto_id = d.producto_id
      JOIN unidad u ON u.unidad_id = p.unidad_id
      LEFT JOIN detalle_recepcion dr ON dr.detalle_orden_id = d.detalle_orden_id
      WHERE d.orden_id = ?
      GROUP BY d.detalle_orden_id, d.orden_id, d.producto_id, p.codigo, p.nombre, u.abreviatura, d.cantidad, d.costo_unitario
      ORDER BY d.detalle_orden_id
    `, [ordenId])
  ]);

  if (!headerRows.length) {
    return res.status(404).json({ ok: false, error: 'Orden no encontrada' });
  }
  res.json({ ok: true, orden: headerRows[0], lineas });
}));

router.post('/ordenes', asyncHandler(async (req, res) => {
  const { proveedor_id, almacen_id, usuario_id, lineas } = req.body || {};
  const result = await callProcedure('CALL sp_crear_orden(?, ?, ?, ?)', [
    Number(proveedor_id),
    Number(almacen_id),
    Number(usuario_id),
    JSON.stringify(lineas || [])
  ]);
  const ordenGenerada = result?.[0]?.orden_generada || null;
  res.status(201).json({ ok: true, orden_generada: ordenGenerada, message: `Orden #${ordenGenerada} creada en BORRADOR` });
}));

router.post('/ordenes/:id/lineas', asyncHandler(async (req, res) => {
  const { producto_id, cantidad, costo_unitario } = req.body || {};
  await query(
    'INSERT INTO detalle_orden (orden_id, producto_id, cantidad, costo_unitario) VALUES (?, ?, ?, ?)',
    [Number(req.params.id), Number(producto_id), Number(cantidad), Number(costo_unitario)]
  );
  res.status(201).json({ ok: true, message: 'Línea agregada al borrador' });
}));

router.delete('/ordenes/:id/lineas/:detalleId', asyncHandler(async (req, res) => {
  await query(
    'DELETE FROM detalle_orden WHERE detalle_orden_id = ? AND orden_id = ?',
    [Number(req.params.detalleId), Number(req.params.id)]
  );
  res.json({ ok: true, message: 'Línea eliminada del borrador' });
}));

router.post('/ordenes/:id/emitir', asyncHandler(async (req, res) => {
  await callProcedure('CALL sp_emitir_orden(?)', [Number(req.params.id)]);
  res.json({ ok: true, message: `Orden #${req.params.id} emitida` });
}));

// --- Recepciones ---
router.get('/recepciones', asyncHandler(async (_req, res) => {
  const [recepciones, pendientes] = await Promise.all([
    query('SELECT * FROM vw_recepciones_proveedores ORDER BY fecha DESC, recepcion_id DESC'),
    query(`
      SELECT oc.orden_id, oc.estado, oc.fecha, pr.nombre AS proveedor, al.nombre AS almacen,
             vp.detalle_orden_id, vp.producto_id, vp.producto, vp.solicitado, vp.recibido, vp.pendiente
      FROM vw_pendiente_compra vp
      JOIN orden_compra oc ON oc.orden_id = vp.orden_id
      JOIN proveedor pr ON pr.proveedor_id = oc.proveedor_id
      JOIN almacen al ON al.almacen_id = oc.almacen_id
      WHERE oc.estado IN ('EMITIDA', 'PARCIAL') AND vp.pendiente > 0
      ORDER BY oc.orden_id DESC, vp.detalle_orden_id
    `)
  ]);
  res.json({ ok: true, recepciones, pendientes });
}));

router.get('/recepciones/:documento/detalle', asyncHandler(async (req, res) => {
  const rows = await query('SELECT * FROM vw_detalle_recepciones WHERE documento = ?', [req.params.documento]);
  res.json({ ok: true, rows });
}));

router.post('/recepciones', asyncHandler(async (req, res) => {
  const { orden_id, usuario_id, documento, lineas } = req.body || {};
  const result = await callProcedure('CALL sp_recibir(?, ?, ?, ?)', [
    Number(orden_id),
    Number(usuario_id),
    String(documento || '').trim(),
    JSON.stringify(lineas || [])
  ]);
  const recepcionGenerada = result?.[0]?.recepcion_generada || null;
  res.status(201).json({ ok: true, recepcion_generada: recepcionGenerada, message: `Recepción #${recepcionGenerada} registrada y stock actualizado` });
}));

// --- Salidas ---
router.get('/salidas', asyncHandler(async (_req, res) => {
  const rows = await query('SELECT * FROM vw_salidas_detalladas ORDER BY fecha DESC');
  res.json({ ok: true, rows });
}));

router.post('/salidas', asyncHandler(async (req, res) => {
  const { almacen_id, usuario_id, motivo_id, documento, lineas } = req.body || {};
  const result = await callProcedure('CALL sp_salida(?, ?, ?, ?, ?)', [
    Number(almacen_id),
    Number(usuario_id),
    Number(motivo_id),
    String(documento || '').trim(),
    JSON.stringify(lineas || [])
  ]);
  const salidaGenerada = result?.[0]?.salida_generada || null;
  res.status(201).json({ ok: true, salida_generada: salidaGenerada, message: `Salida #${salidaGenerada} registrada y stock descontado` });
}));

// --- Kardex ---
router.get('/kardex', asyncHandler(async (req, res) => {
  const { almacen_id, tipo, producto_id } = req.query;
  const conditions = [];
  const params = [];
  if (almacen_id) {
    conditions.push('k.almacen_id = ?');
    params.push(Number(almacen_id));
  }
  if (tipo) {
    conditions.push('k.tipo = ?');
    params.push(tipo);
  }
  if (producto_id) {
    conditions.push('k.producto_id = ?');
    params.push(Number(producto_id));
  }
  const where = conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';
  const rows = await query(`
    SELECT k.movimiento_id, k.fecha, k.almacen_id, a.nombre AS almacen,
           k.producto_id, p.codigo, p.nombre AS producto,
           k.tipo, k.cantidad, k.cantidad_neta, k.documento,
           k.usuario_id, u.nombre AS usuario
    FROM vw_kardex k
    JOIN almacen a ON a.almacen_id = k.almacen_id
    JOIN producto p ON p.producto_id = k.producto_id
    JOIN usuario u ON u.usuario_id = k.usuario_id
    ${where}
    ORDER BY k.fecha DESC, k.movimiento_id DESC
    LIMIT 200
  `, params);
  res.json({ ok: true, rows });
}));

// --- Usuarios y Tiendas ---
router.get('/usuarios', asyncHandler(async (_req, res) => {
  const rows = await query(`
    SELECT u.usuario_id, u.nombre, u.correo, u.rol_id, r.nombre AS rol, u.activo AS estado,
           wc.perfil AS web_perfil
    FROM usuario u
    JOIN rol r ON r.rol_id = u.rol_id
    LEFT JOIN web_cuenta wc ON wc.usuario_id = u.usuario_id
    ORDER BY u.usuario_id
  `);
  res.json({ ok: true, rows });
}));

router.post('/usuarios', asyncHandler(async (req, res) => {
  const { nombre, correo, rol_id, activo = 1 } = req.body || {};
  await callProcedure('CALL sp_registrar_usuario(?, ?, ?, ?)', [
    String(nombre || '').trim(),
    String(correo || '').trim(),
    Number(rol_id),
    activo ? 1 : 0
  ]);
  res.status(201).json({ ok: true, message: 'Usuario creado' });
}));

router.put('/usuarios/:id', asyncHandler(async (req, res) => {
  const { nombre, correo, rol_id } = req.body || {};
  await callProcedure('CALL sp_actualizar_usuario(?, ?, ?, ?)', [
    Number(req.params.id),
    String(nombre || '').trim(),
    String(correo || '').trim(),
    Number(rol_id)
  ]);
  res.json({ ok: true, message: 'Usuario actualizado' });
}));

router.patch('/usuarios/:id/estado', asyncHandler(async (req, res) => {
  const { activo } = req.body || {};
  if (!activo) {
    await callProcedure('CALL sp_desactivar_usuario(?)', [Number(req.params.id)]);
  } else {
    await query('UPDATE usuario SET activo = 1 WHERE usuario_id = ?', [Number(req.params.id)]);
  }
  res.json({ ok: true, message: activo ? 'Usuario activado' : 'Usuario desactivado' });
}));

router.get('/tiendas', asyncHandler(async (_req, res) => {
  const rows = await query('SELECT * FROM vw_tiendas_almacenes ORDER BY tienda_id, almacen_id');
  res.json({ ok: true, rows });
}));

module.exports = router;
