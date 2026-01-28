class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users, id: :uuid do |t|
      t.string :email_address, null: false
      t.string :password_digest, null: false

      # Security fields (HIPAA compliance)
      t.integer :failed_login_attempts, default: 0, null: false
      t.datetime :locked_at
      t.datetime :confirmed_at
      t.datetime :password_changed_at
      t.datetime :last_activity_at

      t.timestamps
    end

    add_index :users, :email_address, unique: true
  end
end
