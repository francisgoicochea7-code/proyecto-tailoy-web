const mysql = require('mysql2/promise');
require('dotenv').config();

const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'proyecto_tailoy',
  allowPublicKeyRetrieval: true,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  decimalNumbers: true,
  timezone: 'local'
});

/**
 * Executes a SQL statement or stored procedure and returns rows cleanly.
 * For CALL statements, mysql2 returns nested result sets; this unwraps the first result array if present.
 */
async function query(sql, params = []) {
  const [rows] = await pool.query(sql, params);
  return rows;
}

async function callProcedure(sql, params = []) {
  const [result] = await pool.query(sql, params);
  if (Array.isArray(result) && Array.isArray(result[0])) {
    return result[0];
  }
  return result;
}

/**
 * Maps MySQL / SIGNAL SQLSTATE '45000' errors into clear HTTP responses.
 */
function formatDbError(err) {
  const status = err && err.sqlState === '45000' ? 400 : 500;
  let message = err?.sqlMessage || err?.message || 'Error inesperado en MySQL';
  if (err?.code === 'ER_DUP_ENTRY') {
    return { status: 409, message: `Registro duplicado: ${message}` };
  }
  return { status, message };
}

module.exports = {
  pool,
  query,
  callProcedure,
  formatDbError
};
