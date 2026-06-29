const { dbQuery } = require('./query');
const { TABLES_SCHEMA, INDEXES_SCHEMA, TRIGGERS_SCHEMA } = require('./schema');
const seeder = require('../seeder');

async function initializeDatabase(forceReset = false) {
  if (forceReset) {
    console.log('[POSTGRESQL] Force reset requested. Wiping schemas...');
    const tables = [
      'users', 'kyc_records', 'kyc_documents', 'kyc_verifications', 
      'cfa_approvals', 'funds', 'investments', 'transactions', 
      'compliance_checks', 'compliance_alerts', 'audit_logs', 
      'sip_schedules', 'notifications', 'system_users'
    ];
    for (const table of tables) {
      await dbQuery.exec(`DROP TABLE IF EXISTS ${table} CASCADE`);
    }
  }

  // 1. Create Tables using PostgreSQL compliant syntax
  await dbQuery.exec(TABLES_SCHEMA);

  // Ensure sip_schedules columns exist for compatibility
  try {
    await dbQuery.exec(`
      ALTER TABLE sip_schedules ADD COLUMN IF NOT EXISTS created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP;
      ALTER TABLE sip_schedules ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP;
    `);
  } catch (err) {
    console.log('[POSTGRESQL] ALTER TABLE warning (sip_schedules columns):', err.message);
  }

  // 2. Create Performance Indices for PostgreSQL
  await dbQuery.exec(INDEXES_SCHEMA);

  // 3. Create PL/pgSQL Triggers to lock audit_logs (WORM Audit Trail)
  await dbQuery.exec(TRIGGERS_SCHEMA.defineFunction);
  await dbQuery.exec(TRIGGERS_SCHEMA.setupTriggers);

  // 4. Seed tables using unified seeder
  if (process.env.SEED_DATABASE === 'true') {
    await seeder.seedDatabase(dbQuery, 'postgres');
    console.log('[POSTGRESQL] Database successfully initialized and seeded.');
  } else {
    console.log('[POSTGRESQL] Database successfully initialized (seeding skipped).');
  }
}

module.exports = {
  initializeDatabase
};
