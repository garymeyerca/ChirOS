class AddCredentialsToMemberships < ActiveRecord::Migration[8.1]
  def change
    add_column :memberships, :license_type, :string
    add_column :memberships, :license_number, :string
    add_column :memberships, :license_state, :string
    add_column :memberships, :license_expiry, :date
    add_column :memberships, :npi_number, :string
  end
end
