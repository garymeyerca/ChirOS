class CreateWebhookEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :webhook_events, id: :uuid do |t|
      t.references :account, foreign_key: true, type: :uuid
      t.string :stripe_event_id, null: false
      t.string :event_type, null: false
      t.datetime :processed_at

      t.datetime :created_at, null: false
    end

    add_index :webhook_events, :stripe_event_id, unique: true
    add_index :webhook_events, :event_type
  end
end
