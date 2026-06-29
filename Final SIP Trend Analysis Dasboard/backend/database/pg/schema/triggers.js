const TRIGGERS_SCHEMA = {
  defineFunction: `
    CREATE OR REPLACE FUNCTION lock_audit_log_trigger()
    RETURNS TRIGGER AS $$
    BEGIN
      RAISE EXCEPTION 'DML Violation: The audit_logs ledger is strictly write-once and cannot be modified or deleted.';
    END;
    $$ LANGUAGE plpgsql;
  `,
  setupTriggers: `
    DROP TRIGGER IF EXISTS lock_audit_log_updates ON audit_logs;
    CREATE TRIGGER lock_audit_log_updates
    BEFORE UPDATE ON audit_logs
    FOR EACH ROW EXECUTE FUNCTION lock_audit_log_trigger();

    DROP TRIGGER IF EXISTS lock_audit_log_deletes ON audit_logs;
    CREATE TRIGGER lock_audit_log_deletes
    BEFORE DELETE ON audit_logs
    FOR EACH ROW EXECUTE FUNCTION lock_audit_log_trigger();
  `
};

module.exports = TRIGGERS_SCHEMA;
