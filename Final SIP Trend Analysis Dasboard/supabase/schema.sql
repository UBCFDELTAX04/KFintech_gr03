-- ============================================================================
-- Aegis Zero-Admin Mutual Fund Platform - Supabase/PostgreSQL Core Database Schema
-- ============================================================================

-- 1. Core Tables
CREATE TABLE IF NOT EXISTS users (
  id VARCHAR(64) PRIMARY KEY, -- Unique user identifier (UUID format)
  email VARCHAR(255) UNIQUE NOT NULL, -- User login email address
  phone VARCHAR(64) UNIQUE NOT NULL, -- Verified contact mobile number
  password_hash VARCHAR(255) NOT NULL, -- Cryptographically hashed user password
  full_name VARCHAR(255) NOT NULL, -- Complete name of user
  date_of_birth VARCHAR(64) NOT NULL, -- ISO date string representing birth date
  role VARCHAR(64) CHECK(role IN ('INVESTOR', 'COMPLIANCE_OFFICER', 'ANALYST', 'FUND_MANAGER')) NOT NULL, -- Role-based access control setting
  status VARCHAR(64) CHECK(status IN ('VERIFIED', 'ACTIVE', 'SUSPENDED', 'DEACTIVATED')) NOT NULL DEFAULT 'ACTIVE', -- Operational access status constraint
  mfa_enabled INTEGER NOT NULL DEFAULT 0, -- Two-factor flag (0 = disabled, 1 = active)
  mfa_secret VARCHAR(255) NULL, -- Encrypted key used for seed generation
  device_fingerprint VARCHAR(255) NULL, -- Device identity footprint tracking logins
  last_login_at VARCHAR(64) NULL, -- ISO timestamp tracker of recent login success
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP, -- Database record creation timestamp
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP -- Database record modification tracking timestamp
);

CREATE TABLE IF NOT EXISTS funds (
  id VARCHAR(64) PRIMARY KEY,
  fund_code VARCHAR(64) UNIQUE NOT NULL,
  fund_name VARCHAR(255) NOT NULL,
  fund_house VARCHAR(255) NOT NULL,
  fund_manager_id VARCHAR(255) NOT NULL,
  category VARCHAR(64) CHECK(category IN ('EQUITY', 'DEBT', 'HYBRID', 'ELSS', 'INDEX', 'LIQUID', 'SECTORAL')) NOT NULL,
  risk_level VARCHAR(64) CHECK(risk_level IN ('LOW', 'MODERATE', 'HIGH', 'VERY_HIGH')) NOT NULL,
  current_nav REAL NOT NULL,
  nav_updated_at VARCHAR(64) NOT NULL,
  min_investment REAL NOT NULL,
  min_sip_amount REAL NOT NULL,
  expense_ratio REAL NOT NULL,
  exit_load_percent REAL DEFAULT 0.0,
  exit_load_period_days INTEGER DEFAULT 0,
  inception_date VARCHAR(64) NOT NULL,
  aum_crores REAL NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS investments (
  id VARCHAR(64) PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  fund_id VARCHAR(64) NOT NULL REFERENCES funds(id) ON DELETE RESTRICT,
  fund_name VARCHAR(255) NOT NULL,
  investment_type VARCHAR(64) CHECK(investment_type IN ('LUMPSUM', 'SIP', 'STP', 'SWP')) NOT NULL,
  amount REAL NOT NULL,
  frequency VARCHAR(64) NULL,
  sip_date INTEGER NULL,
  mandate_status VARCHAR(64) NULL,
  start_date VARCHAR(64) NOT NULL,
  end_date VARCHAR(64) NULL,
  total_units REAL NOT NULL DEFAULT 0.0,
  current_value REAL NOT NULL DEFAULT 0.0,
  status VARCHAR(64) NOT NULL DEFAULT 'ACTIVE',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS transactions (
  id VARCHAR(64) PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  investment_id VARCHAR(64) NOT NULL REFERENCES investments(id) ON DELETE RESTRICT,
  fund_id VARCHAR(64) NOT NULL REFERENCES funds(id) ON DELETE RESTRICT,
  fund_name VARCHAR(255) NOT NULL,
  transaction_type VARCHAR(64) NOT NULL,
  amount REAL NOT NULL,
  nav_applied REAL NULL,
  units REAL NULL,
  stamp_duty REAL NOT NULL DEFAULT 0.0,
  exit_load REAL NOT NULL DEFAULT 0.0,
  status VARCHAR(64) NOT NULL DEFAULT 'INITIATED',
  payment_ref VARCHAR(255) NULL,
  payment_mode VARCHAR(255) NULL,
  settlement_date VARCHAR(64) NULL,
  folio_number VARCHAR(255) NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  settled_at VARCHAR(64) NULL
);

CREATE TABLE IF NOT EXISTS compliance_checks (
  id VARCHAR(64) PRIMARY KEY,
  transaction_id VARCHAR(64) NOT NULL REFERENCES transactions(id) ON DELETE RESTRICT,
  user_id VARCHAR(64) NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  check_type VARCHAR(255) NOT NULL,
  risk_score REAL NOT NULL,
  result VARCHAR(64) CHECK(result IN ('CLEAR', 'SUSPICIOUS', 'BLOCKED')) NOT NULL,
  details TEXT NOT NULL,
  checked_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS compliance_alerts (
  id VARCHAR(64) PRIMARY KEY,
  compliance_check_id VARCHAR(64) NOT NULL REFERENCES compliance_checks(id) ON DELETE RESTRICT,
  user_id VARCHAR(64) NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  alert_type VARCHAR(255) NOT NULL,
  severity VARCHAR(64) CHECK(severity IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL')) NOT NULL,
  description TEXT NOT NULL,
  status VARCHAR(64) CHECK(status IN ('OPEN', 'UNDER_REVIEW', 'RESOLVED', 'STR_FILED', 'DISMISSED')) NOT NULL DEFAULT 'OPEN',
  assigned_to VARCHAR(64) NULL,
  resolved_at VARCHAR(64) NULL,
  resolution_notes TEXT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS audit_logs (
  id VARCHAR(64) PRIMARY KEY,
  actor_id VARCHAR(64) NULL REFERENCES users(id) ON DELETE SET NULL,
  actor_type VARCHAR(64) CHECK(actor_type IN ('USER', 'SYSTEM', 'AI_ENGINE', 'CRON_JOB')) NOT NULL,
  actor_name VARCHAR(255) NOT NULL,
  entity_type VARCHAR(255) NOT NULL,
  entity_id VARCHAR(64) NOT NULL,
  action VARCHAR(64) CHECK(action IN ('CREATE', 'READ', 'UPDATE', 'DELETE', 'LOGIN', 'LOGOUT', 'VERIFY', 'APPROVE', 'REJECT')) NOT NULL,
  changes TEXT NULL,
  ip_address VARCHAR(64) NOT NULL,
  user_agent VARCHAR(512) NULL,
  session_id VARCHAR(64) NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS sip_schedules (
  id VARCHAR(64) PRIMARY KEY,
  investor_name VARCHAR(255) NOT NULL,
  fund_name VARCHAR(255) NOT NULL,
  amount REAL NOT NULL,
  date INTEGER NOT NULL,
  status VARCHAR(64) NOT NULL DEFAULT 'ACTIVE',
  next_debit VARCHAR(64) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS notifications (
  id VARCHAR(64) PRIMARY KEY,
  user_id VARCHAR(64) NULL REFERENCES users(id) ON DELETE CASCADE,
  channel VARCHAR(64) CHECK(channel IN ('EMAIL', 'SMS', 'PUSH', 'IN_APP')) NOT NULL,
  type VARCHAR(255) NOT NULL,
  title VARCHAR(255) NOT NULL,
  body TEXT NOT NULL,
  is_read INTEGER NOT NULL DEFAULT 0,
  sent_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS system_users (
  id VARCHAR(64) PRIMARY KEY,
  fullName VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  role VARCHAR(64) NOT NULL,
  status VARCHAR(64) NOT NULL DEFAULT 'ACTIVE'
);

-- 2. Performance Indexes
CREATE INDEX IF NOT EXISTS idx_users_status ON users(status);
CREATE INDEX IF NOT EXISTS idx_kyc_records_user ON kyc_records(user_id);
CREATE INDEX IF NOT EXISTS idx_cfa_approvals_user ON cfa_approvals(user_id);
CREATE INDEX IF NOT EXISTS idx_investments_user ON investments(user_id);
CREATE INDEX IF NOT EXISTS idx_transactions_user ON transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_compliance_alerts_status ON compliance_alerts(status);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON audit_logs(created_at DESC);

-- 3. PL/pgSQL Triggers (Write-Once Audit Trail)
CREATE OR REPLACE FUNCTION lock_audit_log_trigger()
RETURNS TRIGGER AS $$
BEGIN
  RAISE EXCEPTION 'DML Violation: The audit_logs ledger is strictly write-once and cannot be modified or deleted.';
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS lock_audit_log_updates ON audit_logs;
CREATE TRIGGER lock_audit_log_updates
BEFORE UPDATE ON audit_logs
FOR EACH ROW EXECUTE FUNCTION lock_audit_log_trigger();

DROP TRIGGER IF EXISTS lock_audit_log_deletes ON audit_logs;
CREATE TRIGGER lock_audit_log_deletes
BEFORE DELETE ON audit_logs
FOR EACH ROW EXECUTE FUNCTION lock_audit_log_trigger();
