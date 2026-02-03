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

    # Use existing fixture appointment from account two
    appointment = appointments(:appointment_account_two)

    get appointment_path(appointment)
    assert_response :not_found
  end

  test "user cannot access patients from another account" do
    sign_in(@user_one)

    patient = patients(:patient_account_two)
    get patient_path(patient)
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

  test "patients index only shows current account patients" do
    sign_in(@user_one)

    get patients_path
    assert_response :success

    # Verify we see account one patient identifiers but not account two
    assert_match "P-ABC123", response.body  # patients(:one)
    assert_match "P-DEF456", response.body  # patients(:two)
    assert_no_match "P-XYZ999", response.body  # patient_account_two should not appear
  end

  private

  def sign_in(user)
    post session_path, params: {
      email_address: user.email_address,
      password: "password"
    }
  end
end
