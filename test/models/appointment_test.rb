require "test_helper"

class AppointmentTest < ActiveSupport::TestCase
  def setup
    @appointment = appointments(:one)
  end

  test "validates presence of starts_at" do
    @appointment.starts_at = nil
    assert_not @appointment.valid?
    assert_includes @appointment.errors[:starts_at], "can't be blank"
  end

  test "validates presence of ends_at" do
    @appointment.ends_at = nil
    assert_not @appointment.valid?
    assert_includes @appointment.errors[:ends_at], "can't be blank"
  end

  test "validates ends_at is after starts_at" do
    @appointment.starts_at = Time.current
    @appointment.ends_at = 1.hour.ago
    assert_not @appointment.valid?
    assert_includes @appointment.errors[:ends_at], "must be after start time"
  end

  test "validates cancellation_reason length" do
    @appointment.cancellation_reason = "a" * 501
    assert_not @appointment.valid?
    assert_includes @appointment.errors[:cancellation_reason], "is too long (maximum is 500 characters)"
  end

  test "allows blank cancellation_reason" do
    @appointment.cancellation_reason = nil
    assert @appointment.valid?

    @appointment.cancellation_reason = ""
    assert @appointment.valid?
  end

  test "cancellation_reason within limit is valid" do
    @appointment.cancellation_reason = "a" * 500
    assert @appointment.valid?
  end

  test "generates reminder_token on create" do
    appointment = Appointment.new(
      account: accounts(:one),
      user: users(:practitioner),
      patient: patients(:one),
      service_type: service_types(:one),
      starts_at: 10.days.from_now,
      ends_at: 10.days.from_now + 1.hour
    )
    assert_nil appointment.reminder_token
    appointment.save!
    assert_not_nil appointment.reminder_token
  end

  test "scope for_date_range returns appointments in range" do
    start_date = Date.current
    end_date = Date.current + 7.days

    appointments = Appointment.for_date_range(start_date, end_date)
    appointments.each do |apt|
      assert apt.starts_at < end_date
      assert apt.ends_at > start_date
    end
  end

  test "duration_minutes calculates correctly" do
    @appointment.starts_at = Time.current
    @appointment.ends_at = Time.current + 50.minutes
    assert_equal 50, @appointment.duration_minutes
  end

  test "self_booked? returns true when booking_token_id present" do
    @appointment.booking_token_id = SecureRandom.uuid
    assert @appointment.self_booked?
  end

  test "self_booked? returns false when booking_token_id nil" do
    @appointment.booking_token_id = nil
    assert_not @appointment.self_booked?
  end
end
