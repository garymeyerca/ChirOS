class AddNotificationTracking < ActiveRecord::Migration[8.1]
  def change
    # Appointment reminder tracking
    add_column :appointments, :reminder_sent_at, :datetime
    add_column :appointments, :reminder_token, :string
    add_index :appointments, :reminder_token, unique: true, where: "reminder_token IS NOT NULL"

    # Payment receipt tracking
    add_column :payments, :receipt_sent_at, :datetime
    add_column :payments, :receipt_number, :string
    add_index :payments, :receipt_number, unique: true, where: "receipt_number IS NOT NULL"

    # Account notification settings
    add_column :accounts, :reminder_hours_before, :integer, default: 24
    add_column :accounts, :send_appointment_reminders, :boolean, default: true
    add_column :accounts, :send_payment_receipts, :boolean, default: true
    add_column :accounts, :practice_display_name, :string
    add_column :accounts, :reply_to_email, :string
  end
end
