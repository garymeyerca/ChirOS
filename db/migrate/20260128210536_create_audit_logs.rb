class CreateAuditLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :audit_logs, id: :uuid do |t|
      t.references :user, foreign_key: true, type: :uuid
      t.references :account, foreign_key: true, type: :uuid
      t.string :action, null: false
      t.string :resource_type, null: false
      t.uuid :resource_id
      t.string :ip_address
      t.string :user_agent
      t.string :request_id
      t.jsonb :metadata, default: {}, null: false

      t.datetime :created_at, null: false
    end

    add_index :audit_logs, [:resource_type, :resource_id]
    add_index :audit_logs, :action
    add_index :audit_logs, :created_at

    reversible do |dir|
      dir.up do
        execute <<-SQL
          CREATE OR REPLACE FUNCTION prevent_audit_log_modification()
          RETURNS TRIGGER AS $$
          BEGIN
            IF TG_OP = 'UPDATE' THEN
              RAISE EXCEPTION 'Audit logs are immutable and cannot be updated';
            ELSIF TG_OP = 'DELETE' THEN
              RAISE EXCEPTION 'Audit logs are immutable and cannot be deleted';
            END IF;
            RETURN NULL;
          END;
          $$ LANGUAGE plpgsql;

          CREATE TRIGGER audit_logs_immutability_trigger
          BEFORE UPDATE OR DELETE ON audit_logs
          FOR EACH ROW
          EXECUTE FUNCTION prevent_audit_log_modification();
        SQL
      end

      dir.down do
        execute <<-SQL
          DROP TRIGGER IF EXISTS audit_logs_immutability_trigger ON audit_logs;
          DROP FUNCTION IF EXISTS prevent_audit_log_modification();
        SQL
      end
    end
  end
end
