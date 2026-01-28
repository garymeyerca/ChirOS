class CreateClinicalNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :clinical_notes, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :appointment, null: false, foreign_key: true, type: :uuid
      t.references :author, null: false, foreign_key: { to_table: :users }, type: :uuid

      # Encrypted PHI fields
      t.text :content
      t.string :diagnosis_codes
      t.text :treatment_plan
      t.text :risk_assessment

      # State and immutability
      t.string :status, null: false, default: "draft"
      t.datetime :finalized_at
      t.string :content_hash

      # Soft delete with retention
      t.datetime :deleted_at
      t.datetime :retention_until

      t.timestamps
    end

    add_index :clinical_notes, :status
    add_index :clinical_notes, :finalized_at
    add_index :clinical_notes, :deleted_at
  end
end
