class CreateServiceTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :service_types, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.string :name, null: false
      t.string :category, null: false, default: "standard"
      t.integer :duration_minutes, null: false, default: 50
      t.integer :buffer_before_minutes, default: 0
      t.integer :buffer_after_minutes, default: 10
      t.integer :default_rate_cents, null: false
      t.boolean :available_for_self_booking, default: false, null: false

      t.timestamps
    end

    add_index :service_types, [:account_id, :name], unique: true
    add_index :service_types, :category
  end
end
