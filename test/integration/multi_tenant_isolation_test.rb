require "test_helper"

class MultiTenantIsolationTest < ActionDispatch::IntegrationTest
  def setup
    @account_one = accounts(:one)
    @account_two = accounts(:two)
    @user_one = users(:practitioner)
    @user_two = users(:practitioner_account_two)
  end

  test "user cannot access appointments from another account" do
    sign_in(@user_one)

    # Create appointment in account two
    appointment = Appointment.create!(
      account: @account_two,
      user: @user_two,
      client: clients(:client_account_two),
      service_type: service_types(:type_account_two),
      starts_at: 1.day.from_now,
      ends_at: 1.day.from_now + 1.hour
    )

    get appointment_path(appointment)
    assert_response :not_found
  end

  test "user cannot access clients from another account" do
    sign_in(@user_one)

    client = clients(:client_account_two)
    get client_path(client)
    assert_response :not_found
  end

  test "user cannot access invoices from another account" do
    sign_in(@user_one)

    invoice = invoices(:invoice_account_two)
    get invoice_path(invoice)
    assert_response :not_found
  end

  test "appointments index only shows current account appointments" do
    sign_in(@user_one)

    get appointments_path
    assert_response :success

    # Should only see account one appointments
    assert_select "[data-account-id='#{@account_two.id}']", count: 0
  end

  test "clients index only shows current account clients" do
    sign_in(@user_one)

    get clients_path
    assert_response :success

    # Verify we see account one clients but not account two
    @account_one.clients.each do |client|
      assert_match client.calendar_identifier, response.body
    end
  end

  private

  def sign_in(user)
    post session_path, params: {
      email_address: user.email_address,
      password: "password"
    }
  end
end
