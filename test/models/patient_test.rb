require "test_helper"

class PatientTest < ActiveSupport::TestCase
  def setup
    @patient = patients(:one)
    @account = accounts(:one)
  end

  test "validates presence of calendar_identifier" do
    patient = Patient.new(account: @account, status: "active")
    patient.save
    assert_not_nil patient.calendar_identifier
    assert patient.calendar_identifier.start_with?(Patient::CALENDAR_ID_PREFIX)
  end

  test "validates uniqueness of calendar_identifier within account" do
    patient2 = Patient.new(
      account: @account,
      calendar_identifier: @patient.calendar_identifier,
      status: "active"
    )
    assert_not patient2.valid?
    assert_includes patient2.errors[:calendar_identifier], "has already been taken"
  end

  test "validates status inclusion" do
    @patient.status = "invalid_status"
    assert_not @patient.valid?
    assert_includes @patient.errors[:status], "is not included in the list"
  end

  test "validates status is active, inactive, or discharged" do
    Patient::STATUSES.each do |status|
      @patient.status = status
      assert @patient.valid?, "Expected status '#{status}' to be valid"
    end
  end

  test "full_name combines first and last name" do
    @patient.first_name = "John"
    @patient.last_name = "Doe"
    assert_equal "John Doe", @patient.full_name
  end

  test "full_name handles nil values" do
    @patient.first_name = nil
    @patient.last_name = "Doe"
    assert_equal "Doe", @patient.full_name

    @patient.first_name = "John"
    @patient.last_name = nil
    assert_equal "John", @patient.full_name
  end

  test "active? returns true for active status" do
    @patient.status = "active"
    assert @patient.active?
  end

  test "active? returns false for inactive status" do
    @patient.status = "inactive"
    assert_not @patient.active?
  end

  test "has_email? returns true when email present" do
    @patient.email = "test@example.com"
    assert @patient.has_email?
  end

  test "has_email? returns false when email blank" do
    @patient.email = nil
    assert_not @patient.has_email?

    @patient.email = ""
    assert_not @patient.has_email?
  end

  test "calendar_identifier uses CALENDAR_ID_PREFIX constant" do
    patient = Patient.create!(account: @account, status: "active")
    assert patient.calendar_identifier.start_with?(Patient::CALENDAR_ID_PREFIX)
  end
end
