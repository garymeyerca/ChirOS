class AddPerformanceIndexes < ActiveRecord::Migration[8.1]
  def change
    add_index :appointments, [:account_id, :status], name: "index_appointments_on_account_and_status"
    add_index :appointments, [:account_id, :user_id], name: "index_appointments_on_account_and_user"
    add_index :clinical_notes, [:account_id, :status], name: "index_clinical_notes_on_account_and_status"
    add_index :invoices, [:client_id, :status], name: "index_invoices_on_client_and_status"
    add_index :payments, [:invoice_id, :status], name: "index_payments_on_invoice_and_status"
    add_index :sessions, [:user_id, :last_active_at], name: "index_sessions_on_user_and_last_active"
    add_index :audit_logs, [:account_id, :action], name: "index_audit_logs_on_account_and_action"
  end
end
