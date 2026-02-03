require "test_helper"

class PaymentTest < ActiveSupport::TestCase
  def setup
    @payment = payments(:one)
    @account = accounts(:one)
    @patient = patients(:one)
    @invoice = invoices(:one)
  end

  test "validates presence of amount_cents" do
    @payment.amount_cents = nil
    assert_not @payment.valid?
    assert_includes @payment.errors[:amount_cents], "can't be blank"
  end

  test "validates amount_cents is greater than zero" do
    @payment.amount_cents = 0
    assert_not @payment.valid?

    @payment.amount_cents = -100
    assert_not @payment.valid?
  end

  test "validates status inclusion" do
    @payment.status = "invalid"
    assert_not @payment.valid?
  end

  test "validates status is one of allowed values" do
    Payment::STATUSES.each do |status|
      @payment.status = status
      assert @payment.valid?, "Expected status '#{status}' to be valid"
    end
  end

  test "generates receipt_number on create" do
    payment = Payment.new(
      account: @account,
      patient: @patient,
      invoice: @invoice,
      amount_cents: 10000,
      status: "pending"
    )
    assert_nil payment.receipt_number
    payment.save!
    assert_not_nil payment.receipt_number
    assert payment.receipt_number.start_with?(Payment::RECEIPT_PREFIX)
  end

  test "validates receipt_number uniqueness" do
    existing_receipt = @payment.receipt_number
    payment2 = Payment.new(
      account: @account,
      patient: @patient,
      invoice: @invoice,
      amount_cents: 5000,
      status: "pending",
      receipt_number: existing_receipt
    )
    assert_not payment2.valid?
  end

  test "succeeded? returns true for succeeded status" do
    @payment.status = "succeeded"
    assert @payment.succeeded?
  end

  test "succeeded? returns false for other statuses" do
    %w[pending processing failed refunded].each do |status|
      @payment.status = status
      assert_not @payment.succeeded?, "Expected succeeded? to be false for '#{status}'"
    end
  end

  test "refunded? returns true for refunded status" do
    @payment.status = "refunded"
    assert @payment.refunded?
  end

  test "receipt_due? returns true for succeeded payment without receipt" do
    @payment.status = "succeeded"
    @payment.receipt_sent_at = nil
    assert @payment.receipt_due?
  end

  test "receipt_due? returns false for succeeded payment with receipt" do
    @payment.status = "succeeded"
    @payment.receipt_sent_at = Time.current
    assert_not @payment.receipt_due?
  end

  test "mark_succeeded! updates status" do
    @payment.status = "processing"
    @payment.mark_succeeded!
    assert_equal "succeeded", @payment.status
  end
end
