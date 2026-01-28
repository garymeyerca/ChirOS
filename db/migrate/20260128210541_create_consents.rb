class CreateConsents < ActiveRecord::Migration[8.1]
  def change
    create_table :consents, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :client, null: false, foreign_key: true, type: :uuid
      t.string :consent_type, null: false
      t.string :status, null: false, default: "active"
      t.string :document_version
      t.datetime :granted_at, null: false
      t.datetime :expires_at
      t.datetime :revoked_at

      # Encrypted fields
      t.string :ip_address
      t.text :signature_data

      t.timestamps
    end

    add_index :consents, [:client_id, :consent_type]
    add_index :consents, :status
  end
end
