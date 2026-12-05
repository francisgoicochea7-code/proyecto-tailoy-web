const state = {
  view: 'dashboard',
  catalogTab: 'productos',
  meta: null,
  activeUserId: null,
  loggedAccount: null
};

const VIEW_TITLES = {
  dashboard: ['Dashboard BI', 'Indicadores en tiempo real de proyecto_tailoy'],
  inventario: ['Inventario y Stock', 'Control por almacén, niveles mínimos y reposición'],
  ordenes: ['Órdenes de Compra', 'Creación de borradores, emisión y seguimiento'],
  recepciones: ['Recepciones de Mercadería', 'Ingreso a inventario con actualización automática'],
  salidas: ['Salidas de Almacén', 'Consumo interno, merma y reposición a ventas'],
  kardex: ['Kardex / Movimientos', 'Trazabilidad histórica de entradas y salidas'],
  catalogo: ['Catálogo y Proveedores', 'Productos, proveedores, costos y maestros'],
  usuarios: ['Usuarios y Tiendas', 'Roles, cuentas web, tiendas y almacenes']
};

// --- Helpers ---
async function api(url, options = {}) {
  const res = await fetch(url, {
    headers: { 'Content-Type': 'application/json' },
    ...options
  });
  const data = await res.json();
  if (!res.ok || data.ok === false) {
    throw new Error(data.error || `Error HTTP ${res.status}`);
  }
  return data;
}

function esc(v) {
  return String(v ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function money(v) {
  return `S/ ${Number(v || 0).toFixed(2)}`;
}

function fmtDate(v) {
  if (!v) return '-';
  const d = new Date(v);
  if (Number.isNaN(d.getTime())) return String(v);
  return d.toLocaleString('es-PE', { dateStyle: 'short', timeStyle: 'short' });
}

function toast(msg, type = 'ok') {
  const el = document.createElement('div');
  el.className = `toast ${type}`;
  el.textContent = msg;
  document.getElementById('toast-container').appendChild(el);
  setTimeout(() => el.remove(), 4200);
}

function openModal(title, html) {
  document.getElementById('modal-title').textContent = title;
  document.getElementById('modal-body').innerHTML = html;
  document.getElementById('modal-backdrop').classList.remove('hidden');
}

function closeModal() {
  document.getElementById('modal-backdrop').classList.add('hidden');
}

function badgeEstadoOrden(estado) {
  const map = {
    BORRADOR: 'badge-muted',
    EMITIDA: 'badge-info',
    PARCIAL: 'badge-warn',
    RECIBIDA: 'badge-ok'
  };
  return `<span class="badge ${map[estado] || 'badge-muted'}">${esc(estado)}</span>`;
}

function badgeStock(estado) {
  const map = {
    OPTIMO: ['badge-ok', 'Óptimo'],
    REPOSICION: ['badge-warn', 'Reposición'],
    CRITICO: ['badge-danger', 'Crítico'],
    SIN_STOCK: ['badge-danger', 'Sin stock']
  };
  const [cls, label] = map[estado] || ['badge-muted', estado];
  return `<span class="badge ${cls}">${label}</span>`;
}

// --- Init & Navigation ---
async function checkHealth() {
  const pill = document.getElementById('db-status-pill');
  const txt = document.getElementById('db-status-text');
  try {
    const h = await api('/api/health');
    pill.className = 'db-pill connected';
    txt.textContent = `Conectado · ${h.db} (${h.version})`;
  } catch (err) {
    pill.className = 'db-pill error';
    txt.textContent = `Sin conexión: ${err.message}`;
  }
}

async function loadMeta() {
  state.meta = await api('/api/meta');
  const sel = document.getElementById('active-user-select');
  const activos = state.meta.usuarios.filter((u) => u.activo);
  if (!state.activeUserId && activos.length) {
    const francis = activos.find((u) => u.nombre.toLowerCase().includes('francis'));
    state.activeUserId = francis ? francis.usuario_id : activos[0].usuario_id;
  }
  sel.innerHTML = activos
    .map((u) => `<option value="${u.usuario_id}" ${u.usuario_id === state.activeUserId ? 'selected' : ''}>${esc(u.nombre)} (${esc(u.rol)})</option>`)
    .join('');
}

function switchView(view) {
  state.view = view;
  document.querySelectorAll('.nav-item').forEach((btn) => {
    btn.classList.toggle('active', btn.dataset.view === view);
  });
  const [title, sub] = VIEW_TITLES[view] || ['Tai Loy', ''];
  document.getElementById('page-title').textContent = title;
  document.getElementById('page-subtitle').textContent = sub;
  renderView();
}

async function renderView() {
  const container = document.getElementById('view-container');
  container.innerHTML = '<div class="loading-box">Consultando MySQL...</div>';
  try {
    if (!state.meta) await loadMeta();
    switch (state.view) {
      case 'dashboard': return await renderDashboard(container);
      case 'inventario': return await renderInventario(container);
      case 'ordenes': return await renderOrdenes(container);
      case 'recepciones': return await renderRecepciones(container);
      case 'salidas': return await renderSalidas(container);
      case 'kardex': return await renderKardex(container);
      case 'catalogo': return await renderCatalogo(container);
      case 'usuarios': return await renderUsuarios(container);
    }
  } catch (err) {
    container.innerHTML = `<div class="card"><div class="card-body">Error al cargar la vista: <strong>${esc(err.message)}</strong></div></div>`;
  }
}

// --- 1. Dashboard BI ---
async function renderDashboard(container) {
  const data = await api('/api/dashboard');
  const r = data.resumen;

  container.innerHTML = `
    <div class="kpi-grid">
      <div class="kpi-card accent">
        <div class="kpi-label">Valorización de Inventario</div>
        <div class="kpi-value">${money(r.valor_inventario)}</div>
        <div class="kpi-sub">Basado en costo mínimo referencial</div>
      </div>
      <div class="kpi-card">
        <div class="kpi-label">Productos Activos</div>
        <div class="kpi-value">${r.productos_activos}</div>
        <div class="kpi-sub">${r.total_proveedores} proveedor(es) · ${r.total_almacenes} almacén(es)</div>
      </div>
      <div class="kpi-card ${r.alertas_reposicion > 0 ? 'danger' : 'ok'}">
        <div class="kpi-label">Alertas de Reposición</div>
        <div class="kpi-value">${r.alertas_reposicion}</div>
        <div class="kpi-sub">Productos por debajo del objetivo</div>
      </div>
      <div class="kpi-card">
        <div class="kpi-label">Órdenes Abiertas</div>
        <div class="kpi-value">${r.ordenes_abiertas}</div>
        <div class="kpi-sub">${data.ordenesEstado.map((o) => `${o.estado}: ${o.total}`).join(' · ') || 'Sin órdenes'}</div>
      </div>
    </div>

    <div class="grid-2">
      <div class="card">
        <div class="card-header"><h2>Indicadores por Almacén (vw_indicadores_almacen)</h2></div>
        <div class="card-body table-wrap">
          <table>
            <thead>
              <tr>
                <th>Almacén</th>
                <th class="num">Configurados</th>
                <th class="num">Sin stock</th>
                <th class="num">Críticos</th>
                <th class="num">En reposición</th>
              </tr>
            </thead>
            <tbody>
              ${data.indicadoresAlmacen.map((a) => `
                <tr>
                  <td><strong>${esc(a.almacen)}</strong></td>
                  <td class="num">${a.productos_configurados}</td>
                  <td class="num">${a.productos_sin_stock > 0 ? `<span class="badge badge-danger">${a.productos_sin_stock}</span>` : 0}</td>
                  <td class="num">${a.productos_criticos > 0 ? `<span class="badge badge-danger">${a.productos_criticos}</span>` : 0}</td>
                  <td class="num">${a.productos_reposicion > 0 ? `<span class="badge badge-warn">${a.productos_reposicion}</span>` : 0}</td>
                </tr>
              `).join('')}
            </tbody>
          </table>
        </div>
      </div>

      <div class="card">
        <div class="card-header"><h2>Clasificación ABC (vw_bi_abc)</h2></div>
        <div class="card-body table-wrap">
          <table>
            <thead>
              <tr>
                <th>Producto</th>
                <th class="num">Valor Ref.</th>
                <th class="num">% Acum.</th>
                <th>Clase</th>
              </tr>
            </thead>
            <tbody>
              ${data.abc.slice(0, 8).map((row) => `
                <tr>
                  <td>${esc(row.producto)}</td>
                  <td class="num">${money(row.valor_referencial)}</td>
                  <td class="num">${Number(row.porcentaje_acumulado || 0).toFixed(1)}%</td>
                  <td><span class="badge ${row.clase === 'A' ? 'badge-ok' : row.clase === 'B' ? 'badge-warn' : 'badge-muted'}">Clase ${esc(row.clase)}</span></td>
                </tr>
              `).join('') || '<tr><td colspan="4" class="empty">Sin datos ABC</td></tr>'}
            </tbody>
          </table>
        </div>
      </div>
    </div>

    <div class="grid-2">
      <div class="card">
        <div class="card-header">
          <h2>Reposición Sugerida (vw_reposicion)</h2>
          <button class="btn btn-amber btn-sm" id="go-ordenes-btn">Crear Orden</button>
        </div>
        <div class="card-body table-wrap">
          <table>
            <thead>
              <tr>
                <th>Almacén</th>
                <th>Producto</th>
                <th class="num">Stock</th>
                <th class="num">Mínimo</th>
                <th class="num">Sugerido</th>
              </tr>
            </thead>
            <tbody>
              ${data.reposicion.map((r) => `
                <tr>
                  <td>${esc(r.almacen)}</td>
                  <td><span class="mono">${esc(r.codigo)}</span> ${esc(r.producto)}</td>
                  <td class="num">${r.stock} ${esc(r.unidad)}</td>
                  <td class="num">${r.stock_minimo}</td>
                  <td class="num"><span class="badge badge-warn">+${r.cantidad_sugerida}</span></td>
                </tr>
              `).join('') || '<tr><td colspan="5" class="empty">Todos los productos están sobre el objetivo</td></tr>'}
            </tbody>
          </table>
        </div>
      </div>

      <div class="card">
        <div class="card-header"><h2>Conciliación Inventario vs Kardex (vw_conciliacion)</h2></div>
        <div class="card-body table-wrap">
          <table>
            <thead>
              <tr>
                <th>Almacén ID</th>
                <th>Producto ID</th>
                <th class="num">Stock Tabla</th>
                <th class="num">Saldo Kardex</th>
                <th class="num">Diferencia</th>
              </tr>
            </thead>
            <tbody>
              ${data.conciliacion.map((c) => `
                <tr>
                  <td>#${c.almacen_id}</td>
                  <td>#${c.producto_id}</td>
                  <td class="num">${c.stock}</td>
                  <td class="num">${c.saldo_movimientos}</td>
                  <td class="num"><span class="badge ${Number(c.diferencia) === 0 ? 'badge-ok' : 'badge-danger'}">${c.diferencia}</span></td>
                </tr>
              `).join('') || '<tr><td colspan="5" class="empty">Sin registros de conciliación</td></tr>'}
            </tbody>
          </table>
        </div>
      </div>
    </div>

    <div class="card">
      <div class="card-header"><h2>Últimos Movimientos (vw_kardex)</h2></div>
      <div class="card-body table-wrap">
        <table>
          <thead>
            <tr>
              <th>Fecha</th>
              <th>Tipo</th>
              <th>Documento</th>
              <th>Almacén</th>
              <th>Producto</th>
              <th class="num">Cantidad</th>
              <th>Usuario</th>
            </tr>
          </thead>
          <tbody>
            ${data.movimientosRecientes.map((m) => `
              <tr>
                <td>${fmtDate(m.fecha)}</td>
                <td><span class="badge ${m.tipo === 'ENTRADA' ? 'badge-ok' : 'badge-danger'}">${esc(m.tipo)}</span></td>
                <td class="mono">${esc(m.documento)}</td>
                <td>${esc(m.almacen)}</td>
                <td><span class="mono">${esc(m.codigo)}</span> ${esc(m.producto)}</td>
                <td class="num"><strong>${m.cantidad_neta > 0 ? `+${m.cantidad_neta}` : m.cantidad_neta}</strong></td>
                <td>${esc(m.usuario)}</td>
              </tr>
            `).join('') || '<tr><td colspan="7" class="empty">Sin movimientos registrados</td></tr>'}
          </tbody>
        </table>
      </div>
    </div>
  `;

  document.getElementById('go-ordenes-btn')?.addEventListener('click', () => switchView('ordenes'));
}

// --- 2. Inventario ---
async function renderInventario(container) {
  container.innerHTML = `
    <div class="card">
      <div class="card-header">
        <h2>Stock por Almacén</h2>
        <button class="btn btn-primary btn-sm" id="btn-config-stock">+ Configurar Niveles</button>
      </div>
      <div class="card-body">
        <div class="toolbar">
          <select id="inv-almacen">
            <option value="">Todos los almacenes</option>
            ${state.meta.almacenes.map((a) => `<option value="${a.almacen_id}">${esc(a.nombre)} (${esc(a.tienda)})</option>`).join('')}
          </select>
          <input type="search" id="inv-q" placeholder="Buscar por código, producto o categoría..." style="min-width:260px" />
          <label style="display:flex;align-items:center;gap:6px;font-size:0.88rem">
            <input type="checkbox" id="inv-repo" /> Solo críticos / bajo mínimo
          </label>
          <button class="btn btn-secondary btn-sm" id="inv-filtrar">Filtrar</button>
        </div>
        <div class="table-wrap" id="inv-table-wrap"></div>
      </div>
    </div>
  `;

  async function loadTable() {
    const params = new URLSearchParams();
    const alm = document.getElementById('inv-almacen').value;
    const q = document.getElementById('inv-q').value;
    const repo = document.getElementById('inv-repo').checked;
    if (alm) params.set('almacen_id', alm);
    if (q) params.set('q', q);
    if (repo) params.set('solo_reposicion', '1');
    const data = await api(`/api/inventario?${params.toString()}`);

    document.getElementById('inv-table-wrap').innerHTML = `
      <table>
        <thead>
          <tr>
            <th>Almacén</th>
            <th>Código</th>
            <th>Producto</th>
            <th>Categoría</th>
            <th class="num">Stock</th>
            <th class="num">Mínimo</th>
            <th class="num">Objetivo</th>
            <th>Nivel</th>
            <th>Estado</th>
            <th>Acción</th>
          </tr>
        </thead>
        <tbody>
          ${data.rows.map((r) => {
            const pct = r.stock_objetivo > 0 ? Math.min(100, Math.round((r.stock / r.stock_objetivo) * 100)) : 100;
            const fillCls = r.estado_stock === 'OPTIMO' ? 'ok' : r.estado_stock === 'REPOSICION' ? 'warn' : 'danger';
            return `
              <tr>
                <td>${esc(r.almacen)}</td>
                <td class="mono">${esc(r.codigo)}</td>
                <td><strong>${esc(r.producto)}</strong></td>
                <td>${esc(r.categoria)}</td>
                <td class="num"><strong>${r.stock}</strong> ${esc(r.unidad)}</td>
                <td class="num">${r.stock_minimo}</td>
                <td class="num">${r.stock_objetivo}</td>
                <td><div class="progress"><div class="progress-fill ${fillCls}" style="width:${pct}%"></div></div></td>
                <td>${badgeStock(r.estado_stock)}</td>
                <td><button class="btn btn-secondary btn-sm btn-edit-stock" data-a="${r.almacen_id}" data-p="${r.producto_id}" data-min="${r.stock_minimo}" data-obj="${r.stock_objetivo}">Niveles</button></td>
              </tr>
            `;
          }).join('') || '<tr><td colspan="10" class="empty">No se encontraron registros</td></tr>'}
        </tbody>
      </table>
    `;

    document.querySelectorAll('.btn-edit-stock').forEach((btn) => {
      btn.addEventListener('click', () => openStockModal(btn.dataset.a, btn.dataset.p, btn.dataset.min, btn.dataset.obj));
    });
  }

  function openStockModal(almId = '', prodId = '', minVal = 5, objVal = 20) {
    openModal('Configurar Stock Mínimo y Objetivo (sp_configurar_stock)', `
      <form id="form-stock">
        <div class="form-grid">
          <div class="field">
            <label>Almacén</label>
            <select name="almacen_id" required>
              ${state.meta.almacenes.map((a) => `<option value="${a.almacen_id}" ${String(a.almacen_id) === String(almId) ? 'selected' : ''}>${esc(a.nombre)}</option>`).join('')}
            </select>
          </div>
          <div class="field">
            <label>Producto</label>
            <select name="producto_id" required>
              ${state.meta.productos.map((p) => `<option value="${p.producto_id}" ${String(p.producto_id) === String(prodId) ? 'selected' : ''}>${esc(p.codigo)} · ${esc(p.nombre)}</option>`).join('')}
            </select>
          </div>
          <div class="field">
            <label>Stock Mínimo</label>
            <input type="number" step="0.01" min="0" name="stock_minimo" value="${minVal}" required />
          </div>
          <div class="field">
            <label>Stock Objetivo</label>
            <input type="number" step="0.01" min="0" name="stock_objetivo" value="${objVal}" required />
          </div>
        </div>
        <div class="form-actions">
          <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancelar</button>
          <button type="submit" class="btn btn-primary">Guardar en MySQL</button>
        </div>
      </form>
    `);

    document.getElementById('form-stock').addEventListener('submit', async (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      try {
        await api('/api/inventario/configurar', {
          method: 'POST',
          body: JSON.stringify(Object.fromEntries(fd.entries()))
        });
        toast('Niveles de stock actualizados');
        closeModal();
        loadTable();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  }

  document.getElementById('inv-filtrar').addEventListener('click', loadTable);
  document.getElementById('inv-q').addEventListener('keydown', (e) => { if (e.key === 'Enter') loadTable(); });
  document.getElementById('btn-config-stock').addEventListener('click', () => openStockModal());
  await loadTable();
}

// --- 3. Órdenes de Compra ---
async function renderOrdenes(container) {
  const data = await api('/api/ordenes');
  container.innerHTML = `
    <div class="card">
      <div class="card-header">
        <h2>Órdenes de Compra</h2>
        <button class="btn btn-amber" id="btn-nueva-orden">+ Nueva Orden (BORRADOR)</button>
      </div>
      <div class="card-body table-wrap">
        <table>
          <thead>
            <tr>
              <th># Orden</th>
              <th>Fecha</th>
              <th>Proveedor</th>
              <th>Almacén</th>
              <th>Responsable</th>
              <th class="num">Líneas</th>
              <th class="num">Importe Total</th>
              <th>Estado</th>
              <th>Acciones</th>
            </tr>
          </thead>
          <tbody>
            ${data.rows.map((o) => `
              <tr>
                <td class="mono"><strong>#${o.orden_id}</strong></td>
                <td>${fmtDate(o.fecha)}</td>
                <td>${esc(o.proveedor)}</td>
                <td>${esc(o.almacen)}</td>
                <td>${esc(o.usuario)}</td>
                <td class="num">${o.cantidad_lineas}</td>
                <td class="num"><strong>${money(o.importe_total)}</strong></td>
                <td>${badgeEstadoOrden(o.estado)}</td>
                <td style="display:flex;gap:6px">
                  <button class="btn btn-secondary btn-sm btn-ver-orden" data-id="${o.orden_id}">Detalle</button>
                  ${o.estado === 'BORRADOR' ? `<button class="btn btn-ok btn-sm btn-emitir-orden" data-id="${o.orden_id}">Emitir</button>` : ''}
                </td>
              </tr>
            `).join('') || '<tr><td colspan="9" class="empty">No hay órdenes registradas</td></tr>'}
          </tbody>
        </table>
      </div>
    </div>
  `;

  document.getElementById('btn-nueva-orden').addEventListener('click', openNuevaOrdenModal);
  document.querySelectorAll('.btn-ver-orden').forEach((b) => b.addEventListener('click', () => openOrdenDetalle(b.dataset.id)));
  document.querySelectorAll('.btn-emitir-orden').forEach((b) => {
    b.addEventListener('click', async () => {
      try {
        await api(`/api/ordenes/${b.dataset.id}/emitir`, { method: 'POST' });
        toast(`Orden #${b.dataset.id} emitida`);
        renderView();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  });
}

async function openNuevaOrdenModal() {
  openModal('Nueva Orden de Compra (sp_crear_orden)', `
    <form id="form-nueva-orden">
      <div class="form-grid">
        <div class="field">
          <label>Proveedor</label>
          <select id="oc-proveedor" required>
            ${state.meta.proveedores.map((p) => `<option value="${p.proveedor_id}">${esc(p.nombre)} (${esc(p.documento)})</option>`).join('')}
          </select>
        </div>
        <div class="field">
          <label>Almacén Destino</label>
          <select id="oc-almacen" required>
            ${state.meta.almacenes.map((a) => `<option value="${a.almacen_id}">${esc(a.nombre)}</option>`).join('')}
          </select>
        </div>
      </div>
      <div style="margin-top:16px">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px">
          <strong>Líneas de producto (solo ofrecidos por el proveedor)</strong>
          <button type="button" class="btn btn-secondary btn-sm" id="btn-add-oc-line">+ Agregar línea</button>
        </div>
        <div id="oc-lines-wrap"></div>
      </div>
      <div class="form-actions">
        <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancelar</button>
        <button type="submit" class="btn btn-primary">Crear Orden en BORRADOR</button>
      </div>
    </form>
  `);

  let prodProveedor = [];
  const linesWrap = document.getElementById('oc-lines-wrap');

  function addLineRow() {
    if (!prodProveedor.length) {
      linesWrap.innerHTML = '<div class="empty">Este proveedor no tiene productos asociados en producto_proveedor.</div>';
      return;
    }
    const row = document.createElement('div');
    row.className = 'line-row';
    row.innerHTML = `
      <select class="oc-prod" required>
        ${prodProveedor.map((p) => `<option value="${p.producto_id}" data-costo="${p.costo_referencial}">${esc(p.codigo)} · ${esc(p.nombre)} (Ref: ${money(p.costo_referencial)})</option>`).join('')}
      </select>
      <input type="number" class="oc-cant" step="0.01" min="0.01" value="10" placeholder="Cantidad" required />
      <input type="number" class="oc-costo" step="0.01" min="0" value="${prodProveedor[0].costo_referencial}" placeholder="Costo" required />
      <button type="button" class="btn btn-danger btn-sm btn-del-line">×</button>
    `;
    row.querySelector('.oc-prod').addEventListener('change', (e) => {
      const opt = e.target.selectedOptions[0];
      row.querySelector('.oc-costo').value = opt.dataset.costo || 0;
    });
    row.querySelector('.btn-del-line').addEventListener('click', () => row.remove());
    linesWrap.appendChild(row);
  }

  async function loadProvProds() {
    const provId = document.getElementById('oc-proveedor').value;
    const res = await api(`/api/proveedores/${provId}/productos`);
    prodProveedor = res.rows;
    linesWrap.innerHTML = '';
    addLineRow();
  }

  document.getElementById('oc-proveedor').addEventListener('change', loadProvProds);
  document.getElementById('btn-add-oc-line').addEventListener('click', addLineRow);
  await loadProvProds();

  document.getElementById('form-nueva-orden').addEventListener('submit', async (e) => {
    e.preventDefault();
    const lineas = [...linesWrap.querySelectorAll('.line-row')].map((r) => ({
      producto_id: Number(r.querySelector('.oc-prod').value),
      cantidad: Number(r.querySelector('.oc-cant').value),
      costo: Number(r.querySelector('.oc-costo').value)
    }));
    try {
      const resp = await api('/api/ordenes', {
        method: 'POST',
        body: JSON.stringify({
          proveedor_id: Number(document.getElementById('oc-proveedor').value),
          almacen_id: Number(document.getElementById('oc-almacen').value),
          usuario_id: Number(state.activeUserId),
          lineas
        })
      });
      toast(resp.message);
      closeModal();
      renderView();
    } catch (err) {
      toast(err.message, 'error');
    }
  });
}

async function openOrdenDetalle(ordenId) {
  const data = await api(`/api/ordenes/${ordenId}`);
  const o = data.orden;
  const provProds = (await api(`/api/proveedores/${o.proveedor_id}/productos`)).rows;
  const total = data.lineas.reduce((acc, l) => acc + Number(l.importe_parcial), 0);

  openModal(`Orden de Compra #${o.orden_id}`, `
    <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:10px;margin-bottom:14px">
      <div>
        <div><strong>Proveedor:</strong> ${esc(o.proveedor)} (${esc(o.proveedor_doc)})</div>
        <div><strong>Almacén:</strong> ${esc(o.almacen)} · <strong>Responsable:</strong> ${esc(o.usuario)}</div>
        <div><strong>Fecha:</strong> ${fmtDate(o.fecha)}</div>
      </div>
      <div style="text-align:right">
        <div>${badgeEstadoOrden(o.estado)}</div>
        <div style="font-size:1.2rem;font-weight:700;margin-top:6px">${money(total)}</div>
      </div>
    </div>

    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Producto</th>
            <th class="num">Solicitado</th>
            <th class="num">Recibido</th>
            <th class="num">Pendiente</th>
            <th class="num">Costo Unit.</th>
            <th class="num">Importe</th>
            ${o.estado === 'BORRADOR' ? '<th>Quitar</th>' : ''}
          </tr>
        </thead>
        <tbody>
          ${data.lineas.map((l) => `
            <tr>
              <td><span class="mono">${esc(l.codigo)}</span> ${esc(l.producto)}</td>
              <td class="num">${l.cantidad} ${esc(l.abreviatura)}</td>
              <td class="num">${l.recibido}</td>
              <td class="num">${l.pendiente}</td>
              <td class="num">${money(l.costo_unitario)}</td>
              <td class="num"><strong>${money(l.importe_parcial)}</strong></td>
              ${o.estado === 'BORRADOR' ? `<td><button class="btn btn-danger btn-sm btn-rm-line" data-det="${l.detalle_orden_id}">×</button></td>` : ''}
            </tr>
          `).join('')}
        </tbody>
      </table>
    </div>

    ${o.estado === 'BORRADOR' ? `
      <form id="form-add-line-draft" style="margin-top:16px;padding-top:14px;border-top:1px solid var(--border)">
        <strong style="display:block;margin-bottom:8px">Agregar línea al borrador</strong>
        <div class="line-row">
          <select name="producto_id" required>
            ${provProds.map((p) => `<option value="${p.producto_id}" data-costo="${p.costo_referencial}">${esc(p.codigo)} · ${esc(p.nombre)}</option>`).join('')}
          </select>
          <input type="number" name="cantidad" step="0.01" min="0.01" value="5" required />
          <input type="number" name="costo_unitario" step="0.01" min="0" value="${provProds[0]?.costo_referencial || 0}" required />
          <button type="submit" class="btn btn-primary btn-sm">Agregar</button>
        </div>
      </form>
      <div class="form-actions">
        <button type="button" class="btn btn-ok" id="btn-modal-emitir">Emitir Orden (sp_emitir_orden)</button>
      </div>
    ` : ''}
  `);

  document.querySelectorAll('.btn-rm-line').forEach((btn) => {
    btn.addEventListener('click', async () => {
      try {
        await api(`/api/ordenes/${ordenId}/lineas/${btn.dataset.det}`, { method: 'DELETE' });
        toast('Línea eliminada');
        openOrdenDetalle(ordenId);
        renderView();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  });

  document.getElementById('form-add-line-draft')?.querySelector('select[name="producto_id"]')?.addEventListener('change', (e) => {
    const opt = e.target.selectedOptions[0];
    const costInput = document.getElementById('form-add-line-draft').querySelector('input[name="costo_unitario"]');
    if (opt && costInput) costInput.value = opt.dataset.costo || 0;
  });

  document.getElementById('form-add-line-draft')?.addEventListener('submit', async (e) => {
    e.preventDefault();
    const fd = new FormData(e.target);
    try {
      await api(`/api/ordenes/${ordenId}/lineas`, {
        method: 'POST',
        body: JSON.stringify(Object.fromEntries(fd.entries()))
      });
      toast('Línea agregada');
      openOrdenDetalle(ordenId);
      renderView();
    } catch (err) {
      toast(err.message, 'error');
    }
  });

  document.getElementById('btn-modal-emitir')?.addEventListener('click', async () => {
    try {
      await api(`/api/ordenes/${ordenId}/emitir`, { method: 'POST' });
      toast(`Orden #${ordenId} emitida`);
      closeModal();
      renderView();
    } catch (err) {
      toast(err.message, 'error');
    }
  });
}

// --- 4. Recepciones ---
async function renderRecepciones(container) {
  const data = await api('/api/recepciones');

  const porOrden = {};
  for (const row of data.pendientes) {
    if (!porOrden[row.orden_id]) {
      porOrden[row.orden_id] = { orden_id: row.orden_id, proveedor: row.proveedor, almacen: row.almacen, estado: row.estado, items: [] };
    }
    porOrden[row.orden_id].items.push(row);
  }
  const ordenesPend = Object.values(porOrden);

  container.innerHTML = `
    <div class="card">
      <div class="card-header"><h2>Órdenes Pendientes de Recepción (EMITIDA / PARCIAL)</h2></div>
      <div class="card-body">
        ${ordenesPend.length ? ordenesPend.map((o) => `
          <form class="form-recibir" data-orden="${o.orden_id}" style="border:1px solid var(--border);border-radius:10px;padding:14px;margin-bottom:14px">
            <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;margin-bottom:10px">
              <div><strong>Orden #${o.orden_id}</strong> · ${esc(o.proveedor)} → ${esc(o.almacen)} ${badgeEstadoOrden(o.estado)}</div>
              <div style="display:flex;gap:8px;align-items:center">
                <input type="text" class="rec-doc" placeholder="Documento (ej. GR-001)" required />
                <button type="submit" class="btn btn-ok btn-sm">Registrar Recepción (sp_recibir)</button>
              </div>
            </div>
            <table>
              <thead>
                <tr><th>Producto</th><th class="num">Solicitado</th><th class="num">Recibido</th><th class="num">Pendiente</th><th class="num">Cantidad a recibir</th></tr>
              </thead>
              <tbody>
                ${o.items.map((it) => `
                  <tr>
                    <td>${esc(it.producto)}</td>
                    <td class="num">${it.solicitado}</td>
                    <td class="num">${it.recibido}</td>
                    <td class="num"><strong>${it.pendiente}</strong></td>
                    <td class="num"><input type="number" class="rec-qty" data-det="${it.detalle_orden_id}" step="0.01" min="0" max="${it.pendiente}" value="${it.pendiente}" style="width:110px;text-align:right" /></td>
                  </tr>
                `).join('')}
              </tbody>
            </table>
          </form>
        `).join('') : '<div class="empty">No hay órdenes emitidas o parciales pendientes de recepción. Emite una orden primero.</div>'}
      </div>
    </div>

    <div class="card">
      <div class="card-header"><h2>Historial de Recepciones (vw_recepciones_proveedores)</h2></div>
      <div class="card-body table-wrap">
        <table>
          <thead>
            <tr>
              <th># Recepción</th>
              <th># Orden</th>
              <th>Documento</th>
              <th>Proveedor</th>
              <th>Fecha</th>
              <th>Usuario</th>
              <th>Detalle</th>
            </tr>
          </thead>
          <tbody>
            ${data.recepciones.map((r) => `
              <tr>
                <td class="mono">#${r.recepcion_id}</td>
                <td class="mono">#${r.orden_id}</td>
                <td class="mono"><strong>${esc(r.documento)}</strong></td>
                <td>${esc(r.proveedor)}</td>
                <td>${fmtDate(r.fecha)}</td>
                <td>${esc(r.usuario)}</td>
                <td><button class="btn btn-secondary btn-sm btn-det-rec" data-doc="${esc(r.documento)}">Ver líneas</button></td>
              </tr>
            `).join('') || '<tr><td colspan="7" class="empty">Sin recepciones</td></tr>'}
          </tbody>
        </table>
      </div>
    </div>
  `;

  document.querySelectorAll('.form-recibir').forEach((form) => {
    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      const ordenId = Number(form.dataset.orden);
      const doc = form.querySelector('.rec-doc').value;
      const lineas = [...form.querySelectorAll('.rec-qty')]
        .map((inp) => ({ detalle_id: Number(inp.dataset.det), cantidad: Number(inp.value) }))
        .filter((l) => l.cantidad > 0);
      try {
        const resp = await api('/api/recepciones', {
          method: 'POST',
          body: JSON.stringify({ orden_id: ordenId, usuario_id: Number(state.activeUserId), documento: doc, lineas })
        });
        toast(resp.message);
        renderView();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  });

  document.querySelectorAll('.btn-det-rec').forEach((btn) => {
    btn.addEventListener('click', async () => {
      const det = await api(`/api/recepciones/${encodeURIComponent(btn.dataset.doc)}/detalle`);
      openModal(`Recepción ${btn.dataset.doc}`, `
        <table>
          <thead><tr><th>Código</th><th>Producto</th><th class="num">Cantidad</th><th class="num">Costo Unit.</th><th class="num">Importe</th></tr></thead>
          <tbody>
            ${det.rows.map((r) => `
              <tr>
                <td class="mono">${esc(r.codigo)}</td>
                <td>${esc(r.producto)}</td>
                <td class="num">${r.cantidad_recibida}</td>
                <td class="num">${money(r.costo_unitario)}</td>
                <td class="num">${money(r.importe_recibido)}</td>
              </tr>
            `).join('')}
          </tbody>
        </table>
      `);
    });
  });
}

// --- 5. Salidas ---
async function renderSalidas(container) {
  const data = await api('/api/salidas');
  const activos = state.meta.productos.filter((p) => p.activo);

  container.innerHTML = `
    <div class="card">
      <div class="card-header"><h2>Registrar Salida de Almacén (sp_salida)</h2></div>
      <div class="card-body">
        <form id="form-salida">
          <div class="form-grid">
            <div class="field">
              <label>Almacén</label>
              <select name="almacen_id" required>
                ${state.meta.almacenes.map((a) => `<option value="${a.almacen_id}">${esc(a.nombre)}</option>`).join('')}
              </select>
            </div>
            <div class="field">
              <label>Motivo de Salida</label>
              <select name="motivo_id" required>
                ${state.meta.motivos.map((m) => `<option value="${m.motivo_id}">${esc(m.nombre)}</option>`).join('')}
              </select>
            </div>
            <div class="field">
              <label>Documento (Guía / Vale)</label>
              <input type="text" name="documento" placeholder="Ej. SAL-2026-01" required />
            </div>
          </div>

          <div style="margin-top:14px">
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px">
              <strong>Productos a retirar</strong>
              <button type="button" class="btn btn-secondary btn-sm" id="btn-add-sal-line">+ Agregar producto</button>
            </div>
            <div id="sal-lines-wrap"></div>
          </div>

          <div class="form-actions">
            <button type="submit" class="btn btn-primary">Registrar Salida</button>
          </div>
        </form>
      </div>
    </div>

    <div class="card">
      <div class="card-header"><h2>Historial de Salidas (vw_salidas_detalladas)</h2></div>
      <div class="card-body table-wrap">
        <table>
          <thead>
            <tr>
              <th>Fecha</th>
              <th>Documento</th>
              <th>Almacén</th>
              <th>Motivo</th>
              <th>Código</th>
              <th class="num">Cantidad Retirada</th>
              <th>Usuario</th>
            </tr>
          </thead>
          <tbody>
            ${data.rows.map((s) => `
              <tr>
                <td>${fmtDate(s.fecha)}</td>
                <td class="mono"><strong>${esc(s.documento)}</strong></td>
                <td>${esc(s.almacen)}</td>
                <td><span class="badge badge-info">${esc(s.motivo)}</span></td>
                <td class="mono">${esc(s.codigo)}</td>
                <td class="num"><strong>-${s.cantidad_retirada}</strong></td>
                <td>${esc(s.usuario)}</td>
              </tr>
            `).join('') || '<tr><td colspan="7" class="empty">Sin salidas registradas</td></tr>'}
          </tbody>
        </table>
      </div>
    </div>
  `;

  const salWrap = document.getElementById('sal-lines-wrap');
  function addSalLine() {
    const row = document.createElement('div');
    row.className = 'line-row';
    row.style.gridTemplateColumns = '2fr 1fr auto';
    row.innerHTML = `
      <select class="sal-prod" required>
        ${activos.map((p) => `<option value="${p.producto_id}">${esc(p.codigo)} · ${esc(p.nombre)} (${esc(p.abreviatura)})</option>`).join('')}
      </select>
      <input type="number" class="sal-cant" step="0.01" min="0.01" value="1" required />
      <button type="button" class="btn btn-danger btn-sm btn-del-sal">×</button>
    `;
    row.querySelector('.btn-del-sal').addEventListener('click', () => row.remove());
    salWrap.appendChild(row);
  }
  addSalLine();
  document.getElementById('btn-add-sal-line').addEventListener('click', addSalLine);

  document.getElementById('form-salida').addEventListener('submit', async (e) => {
    e.preventDefault();
    const fd = new FormData(e.target);
    const lineas = [...salWrap.querySelectorAll('.line-row')].map((r) => ({
      producto_id: Number(r.querySelector('.sal-prod').value),
      cantidad: Number(r.querySelector('.sal-cant').value)
    }));
    try {
      const resp = await api('/api/salidas', {
        method: 'POST',
        body: JSON.stringify({
          almacen_id: Number(fd.get('almacen_id')),
          motivo_id: Number(fd.get('motivo_id')),
          documento: fd.get('documento'),
          usuario_id: Number(state.activeUserId),
          lineas
        })
      });
      toast(resp.message);
      renderView();
    } catch (err) {
      toast(err.message, 'error');
    }
  });
}

// --- 6. Kardex ---
async function renderKardex(container) {
  container.innerHTML = `
    <div class="card">
      <div class="card-header"><h2>Kardex de Movimientos (vw_kardex)</h2></div>
      <div class="card-body">
        <div class="toolbar">
          <select id="kx-almacen">
            <option value="">Todos los almacenes</option>
            ${state.meta.almacenes.map((a) => `<option value="${a.almacen_id}">${esc(a.nombre)}</option>`).join('')}
          </select>
          <select id="kx-producto">
            <option value="">Todos los productos</option>
            ${state.meta.productos.map((p) => `<option value="${p.producto_id}">${esc(p.codigo)} · ${esc(p.nombre)}</option>`).join('')}
          </select>
          <select id="kx-tipo">
            <option value="">Todos los tipos</option>
            <option value="ENTRADA">ENTRADA</option>
            <option value="SALIDA">SALIDA</option>
          </select>
          <button class="btn btn-secondary btn-sm" id="kx-filtrar">Filtrar</button>
        </div>
        <div class="table-wrap" id="kx-table"></div>
      </div>
    </div>
  `;

  async function loadKx() {
    const p = new URLSearchParams();
    const a = document.getElementById('kx-almacen').value;
    const pr = document.getElementById('kx-producto').value;
    const t = document.getElementById('kx-tipo').value;
    if (a) p.set('almacen_id', a);
    if (pr) p.set('producto_id', pr);
    if (t) p.set('tipo', t);
    const data = await api(`/api/kardex?${p.toString()}`);

    document.getElementById('kx-table').innerHTML = `
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>Fecha</th>
            <th>Tipo</th>
            <th>Documento</th>
            <th>Almacén</th>
            <th>Producto</th>
            <th class="num">Cant. Neta</th>
            <th>Responsable</th>
          </tr>
        </thead>
        <tbody>
          ${data.rows.map((k) => `
            <tr>
              <td class="mono">#${k.movimiento_id}</td>
              <td>${fmtDate(k.fecha)}</td>
              <td><span class="badge ${k.tipo === 'ENTRADA' ? 'badge-ok' : 'badge-danger'}">${esc(k.tipo)}</span></td>
              <td class="mono">${esc(k.documento)}</td>
              <td>${esc(k.almacen)}</td>
              <td><span class="mono">${esc(k.codigo)}</span> ${esc(k.producto)}</td>
              <td class="num"><strong>${k.cantidad_neta > 0 ? `+${k.cantidad_neta}` : k.cantidad_neta}</strong></td>
              <td>${esc(k.usuario)}</td>
            </tr>
          `).join('') || '<tr><td colspan="8" class="empty">Sin movimientos</td></tr>'}
        </tbody>
      </table>
    `;
  }

  document.getElementById('kx-filtrar').addEventListener('click', loadKx);
  await loadKx();
}

// --- 7. Catálogo y Proveedores ---
async function renderCatalogo(container) {
  container.innerHTML = `
    <div class="card">
      <div class="card-body">
        <div class="tabs">
          <button class="tab-btn ${state.catalogTab === 'productos' ? 'active' : ''}" data-tab="productos">Productos</button>
          <button class="tab-btn ${state.catalogTab === 'proveedores' ? 'active' : ''}" data-tab="proveedores">Proveedores</button>
          <button class="tab-btn ${state.catalogTab === 'maestros' ? 'active' : ''}" data-tab="maestros">Categorías, Marcas y Unidades</button>
        </div>
        <div id="catalog-panel"></div>
      </div>
    </div>
  `;

  document.querySelectorAll('.tab-btn').forEach((b) => {
    b.addEventListener('click', () => {
      state.catalogTab = b.dataset.tab;
      renderCatalogo(container);
    });
  });

  const panel = document.getElementById('catalog-panel');
  if (state.catalogTab === 'productos') return await renderTabProductos(panel);
  if (state.catalogTab === 'proveedores') return await renderTabProveedores(panel);
  return await renderTabMaestros(panel);
}

async function renderTabProductos(panel) {
  const data = await api('/api/productos');
  panel.innerHTML = `
    <div class="toolbar" style="justify-content:space-between">
      <input type="search" id="prod-search" placeholder="Filtrar productos en pantalla..." style="min-width:260px" />
      <button class="btn btn-amber" id="btn-nuevo-prod">+ Nuevo Producto</button>
    </div>
    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>Código</th>
            <th>Producto</th>
            <th>Categoría</th>
            <th>Marca</th>
            <th>Unidad</th>
            <th class="num">Proveedores</th>
            <th class="num">Costo Mín.</th>
            <th>Estado</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody id="prod-tbody">
          ${data.rows.map((p) => `
            <tr data-search="${esc(`${p.codigo} ${p.nombre} ${p.categoria} ${p.marca}`.toLowerCase())}">
              <td class="mono"><strong>${esc(p.codigo)}</strong></td>
              <td>${esc(p.nombre)}</td>
              <td>${esc(p.categoria)}</td>
              <td>${esc(p.marca)}</td>
              <td>${esc(p.unidad)} (${esc(p.abreviatura)})</td>
              <td class="num">${p.cantidad_proveedores}</td>
              <td class="num">${p.costo_minimo != null ? money(p.costo_minimo) : '-'}</td>
              <td><span class="badge ${p.activo ? 'badge-ok' : 'badge-muted'}">${p.activo ? 'Activo' : 'Inactivo'}</span></td>
              <td style="display:flex;gap:6px">
                <button class="btn btn-secondary btn-sm btn-prod-prov" data-id="${p.producto_id}" data-nombre="${esc(p.nombre)}">Proveedores</button>
                <button class="btn btn-secondary btn-sm btn-prod-toggle" data-id="${p.producto_id}" data-activo="${p.activo ? 0 : 1}">${p.activo ? 'Desactivar' : 'Activar'}</button>
              </td>
            </tr>
          `).join('')}
        </tbody>
      </table>
    </div>
  `;

  document.getElementById('prod-search').addEventListener('input', (e) => {
    const q = e.target.value.trim().toLowerCase();
    document.querySelectorAll('#prod-tbody tr').forEach((tr) => {
      tr.style.display = tr.dataset.search.includes(q) ? '' : 'none';
    });
  });

  document.getElementById('btn-nuevo-prod').addEventListener('click', () => {
    openModal('Nuevo Producto (sp_registrar_producto)', `
      <form id="form-prod">
        <div class="form-grid">
          <div class="field"><label>Código</label><input name="codigo" required placeholder="Ej. CUA-002" /></div>
          <div class="field"><label>Nombre</label><input name="nombre" required placeholder="Ej. Cuaderno Rayado" /></div>
          <div class="field"><label>Categoría</label><select name="categoria_id">${state.meta.categorias.map((c) => `<option value="${c.categoria_id}">${esc(c.nombre)}</option>`).join('')}</select></div>
          <div class="field"><label>Marca</label><select name="marca_id">${state.meta.marcas.map((m) => `<option value="${m.marca_id}">${esc(m.nombre)}</option>`).join('')}</select></div>
          <div class="field"><label>Unidad</label><select name="unidad_id">${state.meta.unidades.map((u) => `<option value="${u.unidad_id}">${esc(u.nombre)} (${esc(u.abreviatura)})</option>`).join('')}</select></div>
        </div>
        <div class="form-actions">
          <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancelar</button>
          <button type="submit" class="btn btn-primary">Registrar</button>
        </div>
      </form>
    `);
    document.getElementById('form-prod').addEventListener('submit', async (e) => {
      e.preventDefault();
      try {
        await api('/api/productos', { method: 'POST', body: JSON.stringify(Object.fromEntries(new FormData(e.target).entries())) });
        toast('Producto registrado');
        await loadMeta();
        closeModal();
        renderView();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  });

  document.querySelectorAll('.btn-prod-toggle').forEach((b) => {
    b.addEventListener('click', async () => {
      await api(`/api/productos/${b.dataset.id}/estado`, { method: 'PATCH', body: JSON.stringify({ activo: Number(b.dataset.activo) }) });
      await loadMeta();
      renderView();
    });
  });

  document.querySelectorAll('.btn-prod-prov').forEach((b) => {
    b.addEventListener('click', async () => {
      const pid = b.dataset.id;
      const res = await api(`/api/productos/${pid}/proveedores`);
      openModal(`Proveedores de: ${b.dataset.nombre}`, `
        <table>
          <thead><tr><th>Documento</th><th>Proveedor</th><th class="num">Costo Referencial</th></tr></thead>
          <tbody>
            ${res.rows.map((r) => `<tr><td class="mono">${esc(r.documento)}</td><td>${esc(r.proveedor)}</td><td class="num">${money(r.costo_referencial)}</td></tr>`).join('') || '<tr><td colspan="3" class="empty">Sin proveedores asignados</td></tr>'}
          </tbody>
        </table>
        <form id="form-asignar-prov" style="margin-top:16px;padding-top:14px;border-top:1px solid var(--border)">
          <strong style="display:block;margin-bottom:8px">Asignar Proveedor (sp_registrar_producto_proveedor)</strong>
          <div class="form-grid">
            <div class="field"><label>Proveedor</label><select name="proveedor_id">${state.meta.proveedores.map((pr) => `<option value="${pr.proveedor_id}">${esc(pr.nombre)}</option>`).join('')}</select></div>
            <div class="field"><label>Costo Referencial (S/)</label><input type="number" step="0.01" min="0" name="costo_referencial" required /></div>
          </div>
          <div class="form-actions"><button type="submit" class="btn btn-primary btn-sm">Asignar</button></div>
        </form>
      `);
      document.getElementById('form-asignar-prov').addEventListener('submit', async (e) => {
        e.preventDefault();
        try {
          await api(`/api/productos/${pid}/proveedores`, { method: 'POST', body: JSON.stringify(Object.fromEntries(new FormData(e.target).entries())) });
          toast('Proveedor asignado');
          closeModal();
          renderView();
        } catch (err) {
          toast(err.message, 'error');
        }
      });
    });
  });
}

async function renderTabProveedores(panel) {
  const data = await api('/api/proveedores');
  panel.innerHTML = `
    <div class="toolbar" style="justify-content:flex-end">
      <button class="btn btn-amber" id="btn-nuevo-prov">+ Nuevo Proveedor</button>
    </div>
    <div class="table-wrap">
      <table>
        <thead>
          <tr><th>Documento</th><th>Nombre</th><th>Teléfono</th><th>Correo</th><th class="num">Productos</th><th>Editar</th></tr>
        </thead>
        <tbody>
          ${data.rows.map((p) => `
            <tr>
              <td class="mono">${esc(p.documento)}</td>
              <td><strong>${esc(p.nombre)}</strong></td>
              <td>${esc(p.telefono || '-')}</td>
              <td>${esc(p.correo || '-')}</td>
              <td class="num">${p.productos_ofrecidos}</td>
              <td><button class="btn btn-secondary btn-sm btn-edit-prov" data-id="${p.proveedor_id}" data-tel="${esc(p.telefono || '')}" data-correo="${esc(p.correo || '')}">Editar</button></td>
            </tr>
          `).join('')}
        </tbody>
      </table>
    </div>
  `;

  document.getElementById('btn-nuevo-prov').addEventListener('click', () => {
    openModal('Registrar Proveedor (sp_registrar_proveedor)', `
      <form id="form-prov">
        <div class="form-grid">
          <div class="field"><label>Documento (RUC)</label><input name="documento" required /></div>
          <div class="field"><label>Razón Social</label><input name="nombre" required /></div>
          <div class="field"><label>Teléfono</label><input name="telefono" /></div>
          <div class="field"><label>Correo</label><input type="email" name="correo" /></div>
        </div>
        <div class="form-actions">
          <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancelar</button>
          <button type="submit" class="btn btn-primary">Guardar</button>
        </div>
      </form>
    `);
    document.getElementById('form-prov').addEventListener('submit', async (e) => {
      e.preventDefault();
      try {
        await api('/api/proveedores', { method: 'POST', body: JSON.stringify(Object.fromEntries(new FormData(e.target).entries())) });
        toast('Proveedor registrado');
        await loadMeta();
        closeModal();
        renderView();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  });

  document.querySelectorAll('.btn-edit-prov').forEach((b) => {
    b.addEventListener('click', () => {
      openModal('Actualizar Proveedor (sp_actualizar_proveedor)', `
        <form id="form-edit-prov">
          <div class="form-grid">
            <div class="field"><label>Teléfono</label><input name="telefono" value="${esc(b.dataset.tel)}" /></div>
            <div class="field"><label>Correo</label><input type="email" name="correo" value="${esc(b.dataset.correo)}" /></div>
          </div>
          <div class="form-actions"><button type="submit" class="btn btn-primary">Actualizar</button></div>
        </form>
      `);
      document.getElementById('form-edit-prov').addEventListener('submit', async (e) => {
        e.preventDefault();
        try {
          await api(`/api/proveedores/${b.dataset.id}`, { method: 'PUT', body: JSON.stringify(Object.fromEntries(new FormData(e.target).entries())) });
          toast('Proveedor actualizado');
          closeModal();
          renderView();
        } catch (err) {
          toast(err.message, 'error');
        }
      });
    });
  });
}

async function renderTabMaestros(panel) {
  panel.innerHTML = `
    <div class="grid-2">
      <div class="card">
        <div class="card-header"><h2>Categorías</h2></div>
        <div class="card-body">
          <form class="form-maestro toolbar" data-tipo="categoria">
            <input name="nombre" placeholder="Nueva categoría..." required style="flex:1" />
            <button type="submit" class="btn btn-primary btn-sm">Agregar</button>
          </form>
          <ul>${state.meta.categorias.map((c) => `<li>#${c.categoria_id} · ${esc(c.nombre)}</li>`).join('')}</ul>
        </div>
      </div>

      <div class="card">
        <div class="card-header"><h2>Marcas</h2></div>
        <div class="card-body">
          <form class="form-maestro toolbar" data-tipo="marca">
            <input name="nombre" placeholder="Nueva marca..." required style="flex:1" />
            <button type="submit" class="btn btn-primary btn-sm">Agregar</button>
          </form>
          <ul>${state.meta.marcas.map((m) => `<li>#${m.marca_id} · ${esc(m.nombre)}</li>`).join('')}</ul>
        </div>
      </div>

      <div class="card">
        <div class="card-header"><h2>Unidades</h2></div>
        <div class="card-body">
          <form class="form-maestro toolbar" data-tipo="unidad">
            <input name="nombre" placeholder="Nombre (ej. Caja)" required />
            <input name="abreviatura" placeholder="Abrev. (ej. CAJ)" required style="width:120px" />
            <button type="submit" class="btn btn-primary btn-sm">Agregar</button>
          </form>
          <ul>${state.meta.unidades.map((u) => `<li>#${u.unidad_id} · ${esc(u.nombre)} (${esc(u.abreviatura)})</li>`).join('')}</ul>
        </div>
      </div>
    </div>
  `;

  document.querySelectorAll('.form-maestro').forEach((f) => {
    f.addEventListener('submit', async (e) => {
      e.preventDefault();
      try {
        await api(`/api/maestros/${f.dataset.tipo}`, {
          method: 'POST',
          body: JSON.stringify(Object.fromEntries(new FormData(f).entries()))
        });
        toast('Registro creado');
        await loadMeta();
        renderView();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  });
}

// --- 8. Usuarios y Tiendas ---
async function renderUsuarios(container) {
  const [usuariosRes, tiendasRes] = await Promise.all([api('/api/usuarios'), api('/api/tiendas')]);
  container.innerHTML = `
    <div class="card">
      <div class="card-header">
        <h2>Usuarios y Roles (vw_usuarios_roles)</h2>
        <button class="btn btn-amber" id="btn-nuevo-usuario">+ Nuevo Usuario</button>
      </div>
      <div class="card-body table-wrap">
        <table>
          <thead>
            <tr><th>ID</th><th>Nombre</th><th>Correo</th><th>Rol</th><th>Perfil Web</th><th>Estado</th><th>Acciones</th></tr>
          </thead>
          <tbody>
            ${usuariosRes.rows.map((u) => `
              <tr>
                <td class="mono">#${u.usuario_id}</td>
                <td><strong>${esc(u.nombre)}</strong></td>
                <td>${esc(u.correo)}</td>
                <td>${esc(u.rol)}</td>
                <td>${u.web_perfil ? `<span class="badge badge-info">${esc(u.web_perfil)}</span>` : '<span class="badge badge-muted">Sin cuenta web</span>'}</td>
                <td><span class="badge ${u.estado ? 'badge-ok' : 'badge-danger'}">${u.estado ? 'Activo' : 'Inactivo'}</span></td>
                <td style="display:flex;gap:6px">
                  <button class="btn btn-secondary btn-sm btn-web-acc" data-id="${u.usuario_id}" data-nombre="${esc(u.nombre)}">Clave Web</button>
                  <button class="btn btn-secondary btn-sm btn-usr-toggle" data-id="${u.usuario_id}" data-activo="${u.estado ? 0 : 1}">${u.estado ? 'Desactivar' : 'Activar'}</button>
                </td>
              </tr>
            `).join('')}
          </tbody>
        </table>
      </div>
    </div>

    <div class="card">
      <div class="card-header">
        <h2>Tiendas y Almacenes (vw_tiendas_almacenes)</h2>
        <div style="display:flex;gap:8px">
          <button class="btn btn-secondary btn-sm" id="btn-nueva-tienda">+ Tienda</button>
          <button class="btn btn-primary btn-sm" id="btn-nuevo-almacen">+ Almacén</button>
        </div>
      </div>
      <div class="card-body table-wrap">
        <table>
          <thead><tr><th>Tienda</th><th>Dirección</th><th>Almacén</th></tr></thead>
          <tbody>
            ${tiendasRes.rows.map((t) => `
              <tr>
                <td><strong>${esc(t.tienda)}</strong></td>
                <td>${esc(t.direccion)}</td>
                <td>${t.almacen ? esc(t.almacen) : '<span class="badge badge-muted">Sin almacén</span>'}</td>
              </tr>
            `).join('')}
          </tbody>
        </table>
      </div>
    </div>
  `;

  document.getElementById('btn-nuevo-usuario').addEventListener('click', () => {
    openModal('Nuevo Usuario (sp_registrar_usuario)', `
      <form id="form-usr">
        <div class="form-grid">
          <div class="field"><label>Nombre</label><input name="nombre" required /></div>
          <div class="field"><label>Correo</label><input type="email" name="correo" required /></div>
          <div class="field"><label>Rol</label><select name="rol_id">${state.meta.roles.map((r) => `<option value="${r.rol_id}">${esc(r.nombre)}</option>`).join('')}</select></div>
        </div>
        <div class="form-actions"><button type="submit" class="btn btn-primary">Guardar</button></div>
      </form>
    `);
    document.getElementById('form-usr').addEventListener('submit', async (e) => {
      e.preventDefault();
      try {
        await api('/api/usuarios', { method: 'POST', body: JSON.stringify(Object.fromEntries(new FormData(e.target).entries())) });
        toast('Usuario creado');
        await loadMeta();
        closeModal();
        renderView();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  });

  document.querySelectorAll('.btn-usr-toggle').forEach((b) => {
    b.addEventListener('click', async () => {
      await api(`/api/usuarios/${b.dataset.id}/estado`, { method: 'PATCH', body: JSON.stringify({ activo: Number(b.dataset.activo) }) });
      await loadMeta();
      renderView();
    });
  });

  document.querySelectorAll('.btn-web-acc').forEach((b) => {
    b.addEventListener('click', () => {
      openModal(`Configurar web_cuenta para ${b.dataset.nombre}`, `
        <form id="form-web-acc">
          <div class="form-grid">
            <div class="field"><label>Perfil</label><select name="perfil"><option value="admin">admin</option><option value="compras">compras</option><option value="almacen">almacen</option><option value="lectura">lectura</option></select></div>
            <div class="field"><label>Nueva Contraseña</label><input type="password" name="password" required /></div>
          </div>
          <div class="form-actions"><button type="submit" class="btn btn-primary">Guardar en web_cuenta</button></div>
        </form>
      `);
      document.getElementById('form-web-acc').addEventListener('submit', async (e) => {
        e.preventDefault();
        const fd = Object.fromEntries(new FormData(e.target).entries());
        try {
          await api('/api/auth/web-cuenta', { method: 'POST', body: JSON.stringify({ usuario_id: Number(b.dataset.id), ...fd }) });
          toast('Cuenta web actualizada');
          closeModal();
          renderView();
        } catch (err) {
          toast(err.message, 'error');
        }
      });
    });
  });

  document.getElementById('btn-nueva-tienda').addEventListener('click', () => {
    openModal('Nueva Tienda (sp_registrar_tienda)', `
      <form id="form-tienda">
        <div class="form-grid">
          <div class="field"><label>Nombre</label><input name="nombre" required /></div>
          <div class="field"><label>Dirección</label><input name="direccion" required /></div>
        </div>
        <div class="form-actions"><button type="submit" class="btn btn-primary">Crear Tienda</button></div>
      </form>
    `);
    document.getElementById('form-tienda').addEventListener('submit', async (e) => {
      e.preventDefault();
      try {
        await api('/api/maestros/tienda', { method: 'POST', body: JSON.stringify(Object.fromEntries(new FormData(e.target).entries())) });
        toast('Tienda creada');
        await loadMeta();
        closeModal();
        renderView();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  });

  document.getElementById('btn-nuevo-almacen').addEventListener('click', () => {
    openModal('Nuevo Almacén (sp_registrar_almacen)', `
      <form id="form-almacen">
        <div class="form-grid">
          <div class="field"><label>Tienda</label><select name="tienda_id">${state.meta.tiendas.map((t) => `<option value="${t.tienda_id}">${esc(t.nombre)}</option>`).join('')}</select></div>
          <div class="field"><label>Nombre del Almacén</label><input name="nombre" required /></div>
        </div>
        <div class="form-actions"><button type="submit" class="btn btn-primary">Crear Almacén</button></div>
      </form>
    `);
    document.getElementById('form-almacen').addEventListener('submit', async (e) => {
      e.preventDefault();
      try {
        await api('/api/maestros/almacen', { method: 'POST', body: JSON.stringify(Object.fromEntries(new FormData(e.target).entries())) });
        toast('Almacén creado');
        await loadMeta();
        closeModal();
        renderView();
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  });
}

// --- Modal Auth web_cuenta ---
function openAuthModal() {
  openModal('Validar Acceso con web_cuenta', `
    <p style="margin-bottom:12px;color:var(--muted);font-size:0.88rem">
      Verifica credenciales contra la tabla <code>web_cuenta</code> de MySQL para cambiar el operador activo.
    </p>
    <form id="form-login">
      <div class="form-grid">
        <div class="field"><label>Correo</label><input type="email" name="correo" placeholder="francisgoicochea@gmail.com" required /></div>
        <div class="field"><label>Contraseña</label><input type="password" name="password" required /></div>
      </div>
      <div class="form-actions"><button type="submit" class="btn btn-primary">Iniciar Sesión</button></div>
    </form>
  `);
  document.getElementById('form-login').addEventListener('submit', async (e) => {
    e.preventDefault();
    try {
      const resp = await api('/api/auth/login', { method: 'POST', body: JSON.stringify(Object.fromEntries(new FormData(e.target).entries())) });
      state.activeUserId = resp.usuario.usuario_id;
      state.loggedAccount = resp.usuario;
      document.getElementById('active-user-select').value = String(resp.usuario.usuario_id);
      toast(`Sesión validada: ${resp.usuario.nombre} (${resp.usuario.perfil})`);
      closeModal();
    } catch (err) {
      toast(err.message, 'error');
    }
  });
}

// --- Event Listeners ---
document.querySelectorAll('.nav-item').forEach((btn) => {
  btn.addEventListener('click', () => switchView(btn.dataset.view));
});
document.getElementById('active-user-select').addEventListener('change', (e) => {
  state.activeUserId = Number(e.target.value);
});
document.getElementById('btn-refresh').addEventListener('click', async () => {
  await checkHealth();
  await loadMeta();
  renderView();
});
document.getElementById('btn-auth-modal').addEventListener('click', openAuthModal);
document.getElementById('modal-close').addEventListener('click', closeModal);
document.getElementById('modal-backdrop').addEventListener('click', (e) => {
  if (e.target.id === 'modal-backdrop') closeModal();
});
window.closeModal = closeModal;

(async () => {
  await checkHealth();
  await loadMeta();
  renderView();
})();
