class CreateAppointments < ActiveRecord::Migration[8.1]
  def change
    create_table :appointments, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :client, null: false, foreign_key: true, type: :uuid
      t.references :service_type, null: false, foreign_key: true, type: :uuid
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :status, null: false, default: "scheduled"
      t.string :cancellation_reason
      t.text :internal_notes

      t.timestamps
    end

    add_index :appointments, [:user_id, :starts_at]
    add_index :appointments, [:client_id, :starts_at]
    add_index :appointments, :status
  end
end
