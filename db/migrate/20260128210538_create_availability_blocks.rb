class CreateAvailabilityBlocks < ActiveRecord::Migration[8.1]
  def change
    create_table :availability_blocks, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :service_type, foreign_key: true, type: :uuid
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :rrule

      t.timestamps
    end

    add_index :availability_blocks, [:user_id, :starts_at, :ends_at]
  end
end
