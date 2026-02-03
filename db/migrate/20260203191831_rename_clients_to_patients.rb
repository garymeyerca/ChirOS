class RenameClientsToPatients < ActiveRecord::Migration[8.1]
  def change
    # Rename the table
    rename_table :clients, :patients

    # Rename foreign keys in related tables
    rename_column :appointments, :client_id, :patient_id
    rename_column :invoices, :client_id, :patient_id
    rename_column :payments, :client_id, :patient_id
    rename_column :consents, :client_id, :patient_id
    rename_column :booking_tokens, :client_id, :patient_id
    rename_column :stripe_customers, :client_id, :patient_id
  end
end
