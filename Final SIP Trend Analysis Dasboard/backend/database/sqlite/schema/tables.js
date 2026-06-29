const TABLES_SCHEMA = `
  CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    phone TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    full_name TEXT NOT NULL,
    date_of_birth TEXT NOT NULL,
    role TEXT CHECK(role IN ('INVESTOR', 'COMPLIANCE_OFFICER', 'ANALYST', 'FUND_MANAGER')) NOT NULL,
    status TEXT CHECK(status IN ('PENDING_VERIFICATION', 'VERIFIED', 'KYC_SUBMITTED', 'ACTIVE', 'SUSPENDED', 'DEACTIVATED')) NOT NULL DEFAULT 'PENDING_VERIFICATION',
    mfa_enabled INTEGER NOT NULL DEFAULT 0,
    mfa_secret TEXT NULL,
    device_fingerprint TEXT NULL,
    last_login_at TEXT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS kyc_records (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    pan_number TEXT NOT NULL,
    aadhaar_number TEXT NOT NULL,
    address TEXT NOT NULL,
    status TEXT CHECK(status IN ('SUBMITTED', 'AI_PROCESSING', 'AUTO_APPROVED', 'ESCALATED', 'COMPLIANCE_APPROVED', 'REJECTED')) NOT NULL DEFAULT 'SUBMITTED',
    ai_confidence_score REAL NULL,
    rejection_reason TEXT NULL,
    verified_by TEXT NULL,
    verified_at TEXT NULL,
    submitted_at TEXT DEFAULT CURRENT_TIMESTAMP,
    attempt_number INTEGER NOT NULL DEFAULT 1
  );

  CREATE TABLE IF NOT EXISTS kyc_documents (
    id TEXT PRIMARY KEY,
    kyc_record_id TEXT NOT NULL REFERENCES kyc_records(id) ON DELETE CASCADE,
    document_type TEXT CHECK(document_type IN ('PAN', 'AADHAAR', 'ADDRESS_PROOF', 'PHOTOGRAPH', 'BANK_STATEMENT')) NOT NULL,
    file_path TEXT NOT NULL,
    file_hash TEXT NOT NULL,
    file_size_bytes INTEGER NOT NULL,
    mime_type TEXT NOT NULL,
    ocr_extracted_data TEXT NULL,
    ai_authenticity_score REAL NULL,
    uploaded_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS cfa_approvals (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    kyc_record_id TEXT NOT NULL REFERENCES kyc_records(id) ON DELETE RESTRICT,
    cfa_approval_code TEXT UNIQUE NOT NULL,
    status TEXT CHECK(status IN ('PENDING', 'APPROVED', 'REJECTED', 'EXPIRED')) NOT NULL DEFAULT 'PENDING',
    approved_at TEXT NULL,
    expires_at TEXT NOT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS funds (
    id TEXT PRIMARY KEY,
    fund_code TEXT UNIQUE NOT NULL,
    fund_name TEXT NOT NULL,
    fund_house TEXT NOT NULL,
    fund_manager_id TEXT NOT NULL,
    category TEXT CHECK(category IN ('EQUITY', 'DEBT', 'HYBRID', 'ELSS', 'INDEX', 'LIQUID', 'SECTORAL')) NOT NULL,
    risk_level TEXT CHECK(risk_level IN ('LOW', 'MODERATE', 'HIGH', 'VERY_HIGH')) NOT NULL,
    current_nav REAL NOT NULL,
    nav_updated_at TEXT NOT NULL,
    min_investment REAL NOT NULL,
    min_sip_amount REAL NOT NULL,
    expense_ratio REAL NOT NULL,
    exit_load_percent REAL DEFAULT 0.0,
    exit_load_period_days INTEGER DEFAULT 0,
    inception_date TEXT NOT NULL,
    aum_crores REAL NOT NULL,
    is_active INTEGER NOT NULL DEFAULT 1,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS investments (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    fund_id TEXT NOT NULL REFERENCES funds(id) ON DELETE RESTRICT,
    fund_name TEXT NOT NULL,
    investment_type TEXT CHECK(investment_type IN ('LUMPSUM', 'SIP', 'STP', 'SWP')) NOT NULL,
    amount REAL NOT NULL,
    frequency TEXT NULL,
    sip_date INTEGER NULL,
    mandate_status TEXT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NULL,
    total_units REAL NOT NULL DEFAULT 0.0,
    current_value REAL NOT NULL DEFAULT 0.0,
    status TEXT NOT NULL DEFAULT 'ACTIVE',
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS transactions (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    investment_id TEXT NOT NULL REFERENCES investments(id) ON DELETE RESTRICT,
    fund_id TEXT NOT NULL REFERENCES funds(id) ON DELETE RESTRICT,
    fund_name TEXT NOT NULL,
    transaction_type TEXT NOT NULL,
    amount REAL NOT NULL,
    nav_applied REAL NULL,
    units REAL NULL,
    stamp_duty REAL NOT NULL DEFAULT 0.0,
    exit_load REAL NOT NULL DEFAULT 0.0,
    status TEXT NOT NULL DEFAULT 'INITIATED',
    payment_ref TEXT NULL,
    payment_mode TEXT NULL,
    settlement_date TEXT NULL,
    folio_number TEXT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    settled_at TEXT NULL
  );

  CREATE TABLE IF NOT EXISTS compliance_checks (
    id TEXT PRIMARY KEY,
    transaction_id TEXT NOT NULL REFERENCES transactions(id) ON DELETE RESTRICT,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    check_type TEXT NOT NULL,
    risk_score REAL NOT NULL,
    result TEXT CHECK(result IN ('CLEAR', 'SUSPICIOUS', 'BLOCKED')) NOT NULL,
    details TEXT NOT NULL,
    checked_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS compliance_alerts (
    id TEXT PRIMARY KEY,
    compliance_check_id TEXT NOT NULL REFERENCES compliance_checks(id) ON DELETE RESTRICT,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    alert_type TEXT NOT NULL,
    severity TEXT CHECK(severity IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL')) NOT NULL,
    description TEXT NOT NULL,
    status TEXT CHECK(status IN ('OPEN', 'UNDER_REVIEW', 'RESOLVED', 'STR_FILED', 'DISMISSED')) NOT NULL DEFAULT 'OPEN',
    assigned_to TEXT NULL,
    resolved_at TEXT NULL,
    resolution_notes TEXT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS audit_logs (
    id TEXT PRIMARY KEY,
    actor_id TEXT NULL REFERENCES users(id) ON DELETE SET NULL,
    actor_type TEXT CHECK(actor_type IN ('USER', 'SYSTEM', 'AI_ENGINE', 'CRON_JOB')) NOT NULL,
    actor_name TEXT NOT NULL,
    entity_type TEXT NOT NULL,
    entity_id TEXT NOT NULL,
    action TEXT CHECK(action IN ('CREATE', 'READ', 'UPDATE', 'DELETE', 'LOGIN', 'LOGOUT', 'VERIFY', 'APPROVE', 'REJECT')) NOT NULL,
    changes TEXT NULL,
    ip_address TEXT NOT NULL,
    user_agent TEXT NULL,
    session_id TEXT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS sip_schedules (
    id TEXT PRIMARY KEY,
    investor_name TEXT NOT NULL,
    fund_name TEXT NOT NULL,
    amount REAL NOT NULL,
    date INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'ACTIVE',
    next_debit TEXT NOT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS notifications (
    id TEXT PRIMARY KEY,
    user_id TEXT NULL REFERENCES users(id) ON DELETE CASCADE,
    channel TEXT CHECK(channel IN ('EMAIL', 'SMS', 'PUSH', 'IN_APP')) NOT NULL,
    type TEXT NOT NULL,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    is_read INTEGER NOT NULL DEFAULT 0,
    sent_at TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS system_users (
    id TEXT PRIMARY KEY,
    fullName TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    role TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'ACTIVE'
  );
`;

module.exports = TABLES_SCHEMA;
