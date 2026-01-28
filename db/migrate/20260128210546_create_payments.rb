class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :invoice, null: false, foreign_key: true, type: :uuid
      t.references :client, null: false, foreign_key: true, type: :uuid
      t.integer :amount_cents, null: false
      t.string :status, null: false, default: "pending"

      # Encrypted fields
      t.string :stripe_payment_intent_id
      t.string :stripe_charge_id
      t.string :last_four

      t.timestamps
    end

    add_index :payments, :status
  end
end
