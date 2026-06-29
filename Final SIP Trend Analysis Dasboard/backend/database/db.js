const dbPg = require('./db_pg.js');
const { sqliteQuery, initializeSQLiteDatabase } = require('./sqlite');

let activeEngine = 'sqlite'; // Default to SQLite fallback

// --- UNIFIED GATEWAY INTERACTION ROUTINES ---
const dbQuery = {
  async run(sql, params = []) {
    try {
      if (activeEngine === 'postgres') {
        return await dbPg.dbQuery.run(sql, params);
      }
      return await sqliteQuery.run(sql, params);
    } catch (err) {
      console.error('[DATABASE ERROR - run]:', err.message);
      return { id: null, changes: 0 };
    }
  },
  async get(sql, params = []) {
    try {
      if (activeEngine === 'postgres') {
        return await dbPg.dbQuery.get(sql, params);
      }
      return await sqliteQuery.get(sql, params);
    } catch (err) {
      console.error('[DATABASE ERROR - get]:', err.message);
      return null;
    }
  },
  async all(sql, params = []) {
    try {
      if (activeEngine === 'postgres') {
        return await dbPg.dbQuery.all(sql, params);
      }
      return await sqliteQuery.all(sql, params);
    } catch (err) {
      console.error('[DATABASE ERROR - all]:', err.message);
      return [];
    }
  },
  async exec(sql) {
    try {
      if (activeEngine === 'postgres') {
        return await dbPg.dbQuery.exec(sql);
      }
      return await sqliteQuery.exec(sql);
    } catch (err) {
      console.error('[DATABASE ERROR - exec]:', err.message);
    }
  }
};

// Unified Database Initialization Adapter (Boot Coordinator)
async function initializeDatabase(forceReset = false) {
  console.log('====================================================');
  console.log('[DATABASE] Verifying PostgreSQL instance connectivity...');
  try {
    const isPgOnline = await dbPg.checkConnection();
    if (isPgOnline) {
      console.log('📡 PostgreSQL Server Online & Reachable!');
      console.log('🔧 Active Engine: Native PostgreSQL 16 Pool');
      console.log('====================================================');
      activeEngine = 'postgres';
      await dbPg.initializeDatabase(forceReset);
      return;
    }
  } catch (err) {
    // If PG is offline, fail fast in 3s and fall back gracefully
    console.log('====================================================');
    console.error('⚠️ PostgreSQL initialization error:', err.message);
    console.log('💾 Resilient Fallback: Launching Zero-Admin SQLite...');
    console.log('====================================================');
    activeEngine = 'sqlite';
    try {
      await initializeSQLiteDatabase(forceReset);
    } catch (sqliteErr) {
      console.error('❌ Failed to initialize SQLite fallback database:', sqliteErr.message);
      console.log('⚠️ Database services are offline. Server is running in offline mode.');
    }
  }
}

module.exports = {
  dbQuery,
  initializeDatabase
};
