class CreateNoteAmendments < ActiveRecord::Migration[8.1]
  def change
    create_table :note_amendments, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :clinical_note, null: false, foreign_key: true, type: :uuid
      t.references :author, null: false, foreign_key: { to_table: :users }, type: :uuid

      # Encrypted fields
      t.text :content, null: false
      t.text :reason_for_amendment, null: false

      # Links to parent note state
      t.string :original_content_hash, null: false

      t.datetime :created_at, null: false
    end

    add_index :note_amendments, :created_at
  end
end
