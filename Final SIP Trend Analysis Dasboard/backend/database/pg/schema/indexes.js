const INDEXES_SCHEMA = `
  CREATE INDEX IF NOT EXISTS idx_users_status ON users(status);
  CREATE INDEX IF NOT EXISTS idx_kyc_records_user ON kyc_records(user_id);
  CREATE INDEX IF NOT EXISTS idx_cfa_approvals_user ON cfa_approvals(user_id);
  CREATE INDEX IF NOT EXISTS idx_investments_user ON investments(user_id);
  CREATE INDEX IF NOT EXISTS idx_transactions_user ON transactions(user_id);
  CREATE INDEX IF NOT EXISTS idx_compliance_alerts_status ON compliance_alerts(status);
  CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON audit_logs(created_at DESC);
`;

module.exports = INDEXES_SCHEMA;
