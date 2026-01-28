class CreateAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts, id: :uuid do |t|
      t.string :name, null: false
      t.string :subdomain, null: false
      t.string :timezone, default: "UTC", null: false
      t.jsonb :settings, default: {}, null: false
      t.string :stripe_account_id
      t.string :data_residency, default: "us"
      t.datetime :baa_signed_at

      t.timestamps
    end

    add_index :accounts, :subdomain, unique: true
  end
end
