class CreateClients < ActiveRecord::Migration[8.1]
  def change
    create_table :clients, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid

      # Encrypted PHI fields
      t.string :first_name
      t.string :last_name
      t.string :phone_number
      t.date :date_of_birth
      t.text :address
      t.string :emergency_contact_name
      t.string :emergency_contact_phone
      t.string :emergency_contact_relationship

      # Deterministic encryption (queryable)
      t.string :email

      # Non-PHI
      t.string :calendar_identifier, null: false
      t.string :jurisdiction
      t.string :status, default: "active", null: false

      # Soft delete with retention
      t.datetime :deleted_at
      t.datetime :retention_until

      t.timestamps
    end

    add_index :clients, [:account_id, :calendar_identifier], unique: true
    add_index :clients, [:account_id, :email]
    add_index :clients, :status
    add_index :clients, :deleted_at
  end
end
