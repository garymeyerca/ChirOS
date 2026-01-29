require "test_helper"

class ClientTest < ActiveSupport::TestCase
  def setup
    @client = clients(:one)
    @account = accounts(:one)
  end

  test "validates presence of calendar_identifier" do
    client = Client.new(account: @account, status: "active")
    client.save
    assert_not_nil client.calendar_identifier
    assert client.calendar_identifier.start_with?(Client::CALENDAR_ID_PREFIX)
  end

  test "validates uniqueness of calendar_identifier within account" do
    client2 = Client.new(
      account: @account,
      calendar_identifier: @client.calendar_identifier,
      status: "active"
    )
    assert_not client2.valid?
    assert_includes client2.errors[:calendar_identifier], "has already been taken"
  end

  test "validates status inclusion" do
    @client.status = "invalid_status"
    assert_not @client.valid?
    assert_includes @client.errors[:status], "is not included in the list"
  end

  test "validates status is active, inactive, or discharged" do
    Client::STATUSES.each do |status|
      @client.status = status
      assert @client.valid?, "Expected status '#{status}' to be valid"
    end
  end

  test "full_name combines first and last name" do
    @client.first_name = "John"
    @client.last_name = "Doe"
    assert_equal "John Doe", @client.full_name
  end

  test "full_name handles nil values" do
    @client.first_name = nil
    @client.last_name = "Doe"
    assert_equal "Doe", @client.full_name

    @client.first_name = "John"
    @client.last_name = nil
    assert_equal "John", @client.full_name
  end

  test "active? returns true for active status" do
    @client.status = "active"
    assert @client.active?
  end

  test "active? returns false for inactive status" do
    @client.status = "inactive"
    assert_not @client.active?
  end

  test "has_email? returns true when email present" do
    @client.email = "test@example.com"
    assert @client.has_email?
  end

  test "has_email? returns false when email blank" do
    @client.email = nil
    assert_not @client.has_email?

    @client.email = ""
    assert_not @client.has_email?
  end

  test "calendar_identifier uses CALENDAR_ID_PREFIX constant" do
    client = Client.create!(account: @account, status: "active")
    assert client.calendar_identifier.start_with?(Client::CALENDAR_ID_PREFIX)
  end
end
