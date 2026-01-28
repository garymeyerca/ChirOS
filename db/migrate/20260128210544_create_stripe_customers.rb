class CreateStripeCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :stripe_customers, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :client, null: false, foreign_key: true, type: :uuid

      # Encrypted fields
      t.string :stripe_customer_id
      t.string :default_payment_method_id

      t.timestamps
    end

    add_index :stripe_customers, [:account_id, :client_id], unique: true
  end
end
