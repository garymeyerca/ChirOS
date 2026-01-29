require "test_helper"

class AppointmentPolicyTest < ActiveSupport::TestCase
  def setup
    @account = accounts(:one)
    @appointment = appointments(:one)
    Current.account = @account
  end

  def teardown
    Current.account = nil
  end

  test "index? returns true for any authenticated user" do
    user = users(:one)
    policy = AppointmentPolicy.new(user, Appointment)
    assert policy.index?
  end

  test "show? returns true for any authenticated user" do
    user = users(:one)
    policy = AppointmentPolicy.new(user, @appointment)
    assert policy.show?
  end

  test "create? returns true for practitioners" do
    user = users(:practitioner)
    policy = AppointmentPolicy.new(user, Appointment)
    assert policy.create?
  end

  test "create? returns true for admins" do
    user = users(:admin)
    policy = AppointmentPolicy.new(user, Appointment)
    assert policy.create?
  end

  test "create? returns false for staff" do
    user = users(:staff)
    policy = AppointmentPolicy.new(user, Appointment)
    assert_not policy.create?
  end

  test "confirm? returns true for practitioners" do
    user = users(:practitioner)
    policy = AppointmentPolicy.new(user, @appointment)
    assert policy.confirm?
  end

  test "confirm? returns true for admins" do
    user = users(:admin)
    policy = AppointmentPolicy.new(user, @appointment)
    assert policy.confirm?
  end

  test "confirm? returns false for staff" do
    user = users(:staff)
    policy = AppointmentPolicy.new(user, @appointment)
    assert_not policy.confirm?
  end

  test "cancel? returns true for practitioners" do
    user = users(:practitioner)
    policy = AppointmentPolicy.new(user, @appointment)
    assert policy.cancel?
  end

  test "destroy? returns true for admins only" do
    admin = users(:admin)
    practitioner = users(:practitioner)

    assert AppointmentPolicy.new(admin, @appointment).destroy?
    assert_not AppointmentPolicy.new(practitioner, @appointment).destroy?
  end
end
