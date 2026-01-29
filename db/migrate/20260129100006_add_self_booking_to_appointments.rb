class AddSelfBookingToAppointments < ActiveRecord::Migration[8.1]
  def change
    add_column :appointments, :requires_approval, :boolean, default: false
    add_column :appointments, :approved_at, :datetime
    add_reference :appointments, :approved_by, foreign_key: { to_table: :users }, type: :uuid
    add_reference :appointments, :booking_token, foreign_key: true, type: :uuid

    add_index :appointments, :requires_approval, where: "requires_approval = true"
  end
end
