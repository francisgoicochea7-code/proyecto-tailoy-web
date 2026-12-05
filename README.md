# Tai Loy ERP - Aplicación Web conectada a MySQL (`proyecto_tailoy`)

Aplicación web en **Node.js + Express + MySQL** conectada en tiempo real a la base de datos `proyecto_tailoy` (tablas, vistas BI, triggers y procedimientos almacenados).

## Requisitos

- Node.js 18+
- MySQL Server 8.0 con la base de datos `proyecto_tailoy`

## Configuración e inicio

1. Instala las dependencias:

   ```bash
   npm install
   ```

2. Crea un archivo `.env` tomando como base `.env.example` y coloca tus credenciales de MySQL:

   ```env
   PORT=3000
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_USER=root
   DB_PASSWORD="tu_password"
   DB_NAME=proyecto_tailoy
   ```

3. Inicia el servidor:

   ```bash
   npm start
   ```

4. Abre en tu navegador: `http://localhost:3000`

## Módulos incluidos

- **Dashboard BI**: KPIs, `vw_indicadores_almacen`, `vw_bi_abc`, `vw_reposicion`, `vw_conciliacion` y `vw_kardex`.
- **Inventario y Stock**: consulta de `vw_stock` y configuración mediante `sp_configurar_stock`.
- **Órdenes de Compra**: creación (`sp_crear_orden`), edición de borradores y emisión (`sp_emitir_orden`).
- **Recepciones y Salidas**: ingresos (`sp_recibir`) y salidas (`sp_salida`) integrados con triggers de stock y kardex.
- **Catálogo, Proveedores y Maestros**: productos, proveedores, costos referenciales, categorías, marcas y unidades.
- **Usuarios y Tiendas**: gestión de usuarios, roles, cuentas web (`web_cuenta`), tiendas y almacenes.

## Base de datos (`database/`)

- `database/schema_proyecto_tailoy.sql`: estructura completa de `proyecto_tailoy` (tablas, vistas, triggers y procedimientos almacenados, incluyendo `sp_reporte_trimestral_abastecimiento`).
- `database/consultas_75_100_corregidas.sql`: consultas 75 a 100 adaptadas a los nombres exactos de columnas de `proyecto_tailoy`.
