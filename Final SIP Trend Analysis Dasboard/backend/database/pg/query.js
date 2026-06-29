const { pool } = require('./connection');

// Helper: Translate SQLite '?' parameter placeholders to PostgreSQL '$1', '$2', etc.
function translateSqlToPg(sql) {
  let index = 1;
  return sql.replace(/\?/g, () => `$${index++}`);
}

// Unified query wrapper implementing the PostgreSQL client pool and SQL translation
const dbQuery = {
  async run(sql, params = []) {
    const pgSql = translateSqlToPg(sql);
    const res = await pool.query(pgSql, params);
    return { id: res.oid || null, changes: res.rowCount };
  },
  async get(sql, params = []) {
    const pgSql = translateSqlToPg(sql);
    const res = await pool.query(pgSql, params);
    return res.rows[0] || null;
  },
  async all(sql, params = []) {
    const pgSql = translateSqlToPg(sql);
    const res = await pool.query(pgSql, params);
    return res.rows;
  },
  async exec(sql) {
    // exec runs raw SQL blocks. In PG, we just query it.
    await pool.query(sql);
  }
};

module.exports = {
  translateSqlToPg,
  dbQuery
};
