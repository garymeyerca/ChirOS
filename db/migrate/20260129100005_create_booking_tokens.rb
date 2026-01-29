class CreateBookingTokens < ActiveRecord::Migration[8.1]
  def change
    create_table :booking_tokens, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :client, null: false, foreign_key: true, type: :uuid
      t.string :token, null: false
      t.string :purpose, null: false, default: "booking"
      t.datetime :expires_at
      t.integer :uses_count, default: 0, null: false
      t.integer :max_uses
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :booking_tokens, :token, unique: true
    add_index :booking_tokens, [:account_id, :purpose]
    add_index :booking_tokens, :expires_at
    add_index :booking_tokens, :active
  end
end
