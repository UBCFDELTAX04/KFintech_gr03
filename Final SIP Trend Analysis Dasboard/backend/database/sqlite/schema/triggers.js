const TRIGGERS_SCHEMA = `
  DROP TRIGGER IF EXISTS lock_audit_log_updates;
  CREATE TRIGGER lock_audit_log_updates
  BEFORE UPDATE ON audit_logs
  BEGIN
    SELECT raise(FAIL, 'DML Violation: The audit_logs ledger is strictly write-once and cannot be modified.');
  END;

  DROP TRIGGER IF EXISTS lock_audit_log_deletes;
  CREATE TRIGGER lock_audit_log_deletes
  BEFORE DELETE ON audit_logs
  BEGIN
    SELECT raise(FAIL, 'DML Violation: The audit_logs ledger is strictly write-once and cannot be deleted.');
  END;
`;

module.exports = TRIGGERS_SCHEMA;
