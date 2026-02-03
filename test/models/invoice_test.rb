require "test_helper"

class InvoiceTest < ActiveSupport::TestCase
  def setup
    @invoice = invoices(:one)
    @account = accounts(:one)
    @patient = patients(:one)
  end

  test "generates invoice_number on create" do
    Payment.where(invoice: Invoice.where(account: @account)).delete_all
    Invoice.where(account: @account).delete_all
    invoice = Invoice.new(
      account: @account,
      patient: @patient,
      subtotal_cents: 10000,
      tax_cents: 0
    )
    assert_nil invoice.invoice_number
    invoice.save!
    assert_not_nil invoice.invoice_number
    assert invoice.invoice_number.start_with?(Invoice::NUMBER_PREFIX)
  end

  test "invoice_number format includes year" do
    Payment.where(invoice: Invoice.where(account: @account)).delete_all
    Invoice.where(account: @account).delete_all
    invoice = Invoice.create!(
      account: @account,
      patient: @patient,
      subtotal_cents: 10000,
      tax_cents: 0
    )
    year = Time.current.year
    assert_match(/^#{Invoice::NUMBER_PREFIX}-#{year}-\d{5}$/, invoice.invoice_number)
  end

  test "validates subtotal_cents is not negative" do
    @invoice.subtotal_cents = -100
    assert_not @invoice.valid?
  end

  test "validates tax_cents is not negative" do
    @invoice.tax_cents = -100
    assert_not @invoice.valid?
  end

  test "calculates total from subtotal and tax" do
    Payment.where(invoice: Invoice.where(account: @account)).delete_all
    Invoice.where(account: @account).delete_all
    invoice = Invoice.new(
      account: @account,
      patient: @patient,
      subtotal_cents: 10000,
      tax_cents: 500
    )
    invoice.save!
    assert_equal 10500, invoice.total_cents
  end

  test "balance_due_cents returns full amount when no payments" do
    @invoice.payments.destroy_all
    assert_equal @invoice.total_cents, @invoice.balance_due_cents
  end

  test "fully_paid? returns true when balance is zero or less" do
    @invoice.update!(total_cents: 10000)
    @invoice.payments.destroy_all
    @invoice.payments.create!(
      account: @account,
      patient: @patient,
      amount_cents: 10000,
      status: "succeeded"
    )
    assert @invoice.fully_paid?
  end

  test "fully_paid? returns false when balance remains" do
    @invoice.update!(total_cents: 10000)
    @invoice.payments.destroy_all
    @invoice.payments.create!(
      account: @account,
      patient: @patient,
      amount_cents: 5000,
      status: "succeeded"
    )
    assert_not @invoice.fully_paid?
  end

  test "state machine transitions from draft to open" do
    @invoice.update!(status: "draft")
    assert @invoice.may_finalize_invoice?
    @invoice.finalize_invoice!
    assert_equal "open", @invoice.status
  end

  test "state machine transitions from open to paid" do
    @invoice.update!(status: "open")
    assert @invoice.may_mark_paid?
    @invoice.mark_paid!
    assert_equal "paid", @invoice.status
  end

  test "state machine allows voiding draft invoices" do
    @invoice.update!(status: "draft")
    assert @invoice.may_void_invoice?
    @invoice.void_invoice!
    assert_equal "void", @invoice.status
  end
end
