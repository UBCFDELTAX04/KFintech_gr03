const { Pool } = require('pg');

// PostgreSQL Connection Pool configuration
// Uses DATABASE_URL environment variable if set, otherwise defaults to local postgres docker/native defaults
const connectionString = process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5432/mutual_fund_platform';

const pool = new Pool({
  connectionString,
  connectionTimeoutMillis: 10000 // 10 seconds timeout for remote cloud databases like Supabase
});

// Add error event listener to handle unexpected socket failures on idle clients without crashing
pool.on('error', (err) => {
  console.error('Unexpected database pool error:', err.message);
});

// Check if PostgreSQL is online and reachable
async function checkConnection() {
  const client = await pool.connect();
  try {
    await client.query('SELECT 1');
    return true;
  } finally {
    client.release();
  }
}

module.exports = {
  pool,
  checkConnection
};
