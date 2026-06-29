const FUNDS_DATA = [
  { id: 'fnd-1', code: '500120', name: 'GrowTech Large Cap Bluechip Fund', category: 'EQUITY', risk: 'HIGH', nav: 84.32, aum: 4820.50, manager: 'Sarah Jenkins' },
  { id: 'fnd-2', code: '500121', name: 'Apex Mid Cap Opportunities Fund', category: 'EQUITY', risk: 'VERY_HIGH', nav: 112.45, aum: 3150.20, manager: 'Sarah Jenkins' },
  { id: 'fnd-3', code: '500122', name: 'Vanguard Small Cap Momentum Fund', category: 'EQUITY', risk: 'VERY_HIGH', nav: 45.60, aum: 1840.10, manager: 'Amit Patel' },
  { id: 'fnd-4', code: '500123', name: 'Alpha Flexi Cap Multi-Asset Fund', category: 'EQUITY', risk: 'HIGH', nav: 62.15, aum: 5120.40, manager: 'Sarah Jenkins' },
  { id: 'fnd-5', code: '500124', name: 'TaxSaver ELSS Tax Shield Fund', category: 'ELSS', risk: 'HIGH', nav: 95.30, aum: 1420.80, manager: 'Amit Patel' },
  { id: 'fnd-6', code: '500125', name: 'Vanguard Hybrid Balanced Allocation Fund', category: 'HYBRID', risk: 'MODERATE', nav: 46.80, aum: 3120.40, manager: 'Amit Patel' },
  { id: 'fnd-7', code: '500126', name: 'Apex Dynamic Debt Reserve Fund', category: 'DEBT', risk: 'LOW', nav: 24.15, aum: 2150.80, manager: 'Robert Chen' },
  { id: 'fnd-8', code: '500127', name: 'Sovereign Liquid Cash Reserve Fund', category: 'LIQUID', risk: 'LOW', nav: 12.45, aum: 6420.10, manager: 'Robert Chen' },
  { id: 'fnd-9', code: '500128', name: 'GrowTech Nifty 50 Index Passive Fund', category: 'INDEX', risk: 'HIGH', nav: 35.80, aum: 2740.30, manager: 'Sarah Jenkins' },
  { id: 'fnd-10', code: '500129', name: 'GreenEnergy Sectoral ESG Fund', category: 'SECTORAL', risk: 'VERY_HIGH', nav: 56.90, aum: 1240.20, manager: 'Sarah Jenkins' }
];

async function seedDatabase(dbQuery, engine = 'sqlite') {
  console.log(`[SEEDER] Running reference catalog seeder for ${engine.toUpperCase()}...`);
  try {
    // 1. Wipe mock transactional and user records
    await dbQuery.exec('DELETE FROM compliance_alerts');
    await dbQuery.exec('DELETE FROM compliance_checks');
    await dbQuery.exec('DELETE FROM transactions');
    await dbQuery.exec('DELETE FROM investments');
    await dbQuery.exec('DELETE FROM funds');
    await dbQuery.exec('DELETE FROM users');
    await dbQuery.exec('DELETE FROM system_users');
    await dbQuery.exec('DELETE FROM sip_schedules');
    console.log('[SEEDER] All transactional tables cleared.');

    // 2. Seed reference funds catalog
    for (const f of FUNDS_DATA) {
      await dbQuery.run(`
        INSERT INTO funds (id, fund_code, fund_name, fund_house, fund_manager_id, category, risk_level, current_nav, nav_updated_at, min_investment, min_sip_amount, expense_ratio, inception_date, aum_crores)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      `, [f.id, f.code, f.name, 'Fintech Asset Management', f.manager, f.category, f.risk, f.nav, '2026-06-25', 500, 500, 0.01, '2020-01-15', f.aum]);
    }
    console.log('[SEEDER] Reference funds catalog seeded successfully.');
  } catch (err) {
    console.error('[SEEDER] Seeding failed:', err.message);
  }
}

module.exports = {
  seedDatabase
};
