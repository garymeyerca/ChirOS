# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Seeding database..."

# Create a demo account
account = Account.find_or_create_by!(subdomain: "demo") do |a|
  a.name = "Demo Practice"
  a.timezone = "America/New_York"
  a.settings = { booking_lead_time_hours: 24 }
end
puts "Created account: #{account.name}"

# Create an owner user
user = User.find_or_create_by!(email_address: "therapist@example.com") do |u|
  u.password = "password123"
  u.password_changed_at = Time.current
  u.confirmed_at = Time.current
end
puts "Created user: #{user.email_address}"

# Create membership
Membership.find_or_create_by!(user: user, account: account) do |m|
  m.role = "owner"
end
puts "Created membership for user"

# Set current tenant for seeding
ActsAsTenant.current_tenant = account

# Create service types
service_types = [
  { name: "Initial Consultation", category: "intake", duration_minutes: 60, default_rate_cents: 20000 },
  { name: "Individual Therapy", category: "standard", duration_minutes: 50, default_rate_cents: 15000 },
  { name: "Extended Session", category: "extended", duration_minutes: 80, default_rate_cents: 22500 },
  { name: "Couples Therapy", category: "standard", duration_minutes: 60, default_rate_cents: 18000, available_for_self_booking: true }
]

service_types.each do |attrs|
  ServiceType.find_or_create_by!(name: attrs[:name]) do |st|
    st.assign_attributes(attrs)
  end
end
puts "Created #{ServiceType.count} service types"

# Create sample clients
clients = [
  { first_name: "John", last_name: "Smith", email: "john.smith@example.com", phone_number: "555-0101" },
  { first_name: "Jane", last_name: "Doe", email: "jane.doe@example.com", phone_number: "555-0102" },
  { first_name: "Alex", last_name: "Johnson", email: "alex.j@example.com", phone_number: "555-0103" }
]

clients.each do |attrs|
  Client.find_or_create_by!(email: attrs[:email]) do |c|
    c.assign_attributes(attrs)
    c.jurisdiction = "NY"
    c.status = "active"
  end
end
puts "Created #{Client.count} clients"

puts "Seeding complete!"
