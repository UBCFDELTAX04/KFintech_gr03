const sqliteQuery = require('./query');
const { TABLES_SCHEMA, INDEXES_SCHEMA, TRIGGERS_SCHEMA } = require('./schema');
const seeder = require('../seeder.js');

async function initializeSQLiteDatabase(forceReset = false) {
  if (forceReset) {
    console.log('[SQLITE] Force reset requested. Dropping database tables...');
    const tables = [
      'users', 'kyc_records', 'kyc_documents', 'kyc_verifications', 
      'cfa_approvals', 'funds', 'investments', 'transactions', 
      'compliance_checks', 'compliance_alerts', 'audit_logs', 
      'sip_schedules', 'notifications', 'system_users'
    ];
    for (const table of tables) {
      await sqliteQuery.run(`DROP TABLE IF EXISTS ${table}`);
    }
  }

  // 1. Create SQLite Tables
  await sqliteQuery.exec(TABLES_SCHEMA);

  // 2. Create SQLite Indices
  await sqliteQuery.exec(INDEXES_SCHEMA);

  // 3. Create SQLite triggers
  await sqliteQuery.exec(TRIGGERS_SCHEMA);

  // 4. Seed SQLite database using unified seeder
  if (process.env.SEED_DATABASE === 'true') {
    await seeder.seedDatabase(sqliteQuery, 'sqlite');
    console.log('[SQLITE] SQLite Relational Database initialized and seeded successfully.');
  } else {
    console.log('[SQLITE] SQLite Relational Database initialized successfully (seeding skipped).');
  }
}

module.exports = {
  initializeSQLiteDatabase
};
