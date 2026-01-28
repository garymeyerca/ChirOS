class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :client, null: false, foreign_key: true, type: :uuid
      t.references :appointment, foreign_key: true, type: :uuid
      t.string :invoice_number, null: false
      t.string :status, null: false, default: "draft"
      t.integer :subtotal_cents, null: false, default: 0
      t.integer :tax_cents, null: false, default: 0
      t.integer :total_cents, null: false, default: 0

      # Encrypted
      t.string :stripe_invoice_id

      # Soft delete with retention
      t.datetime :deleted_at
      t.datetime :retention_until

      t.timestamps
    end

    add_index :invoices, [:account_id, :invoice_number], unique: true
    add_index :invoices, :status
    add_index :invoices, :deleted_at
  end
end
