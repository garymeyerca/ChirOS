class AddSelfBookingSettingsToAccounts < ActiveRecord::Migration[8.1]
  def change
    add_column :accounts, :self_booking_enabled, :boolean, default: false
    add_column :accounts, :self_booking_requires_approval, :boolean, default: true
    add_column :accounts, :self_booking_advance_days, :integer, default: 30
    add_column :accounts, :self_booking_minimum_notice_hours, :integer, default: 24
  end
end
