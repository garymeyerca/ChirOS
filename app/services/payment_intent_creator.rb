class PaymentIntentCreator
  Result = Struct.new(:success?, :payment, :client_secret, :error, keyword_init: true)

  def initialize(invoice:, booking_token: nil)
    @invoice = invoice
    @booking_token = booking_token
    @patient = invoice.patient
    @account = invoice.account
  end

  def call
    return error_result("Invoice is already paid") if @invoice.paid?
    return error_result("Invoice is not open for payment") unless @invoice.open?
    return error_result("Invalid payment link") if @booking_token && !@booking_token.valid_for_use?

    ActiveRecord::Base.transaction do
      stripe_customer = find_or_create_stripe_customer
      payment_intent = create_stripe_payment_intent(stripe_customer)
      payment = create_payment_record(payment_intent)

      @booking_token&.record_use!

      success_result(payment, payment_intent.client_secret)
    end
  rescue Stripe::StripeError => e
    Rails.logger.error("Stripe error: #{e.message}")
    error_result("Payment processing error: #{e.message}")
  rescue => e
    Rails.logger.error("Payment intent error: #{e.message}")
    error_result("An error occurred. Please try again.")
  end

  private

  def find_or_create_stripe_customer
    existing = @account.stripe_customers.find_by(patient: @patient)
    return existing if existing&.stripe_customer_id.present?

    stripe_customer = Stripe::Customer.create(
      email: @patient.email,
      name: @patient.calendar_identifier, # Use identifier, not real name for PHI protection
      metadata: {
        account_id: @account.id,
        patient_id: @patient.id,
        calendar_identifier: @patient.calendar_identifier
      }
    )

    @account.stripe_customers.create!(
      patient: @patient,
      stripe_customer_id: stripe_customer.id
    )
  end

  def create_stripe_payment_intent(stripe_customer)
    Stripe::PaymentIntent.create(
      amount: @invoice.total_cents,
      currency: "usd",
      customer: stripe_customer.stripe_customer_id,
      metadata: {
        invoice_id: @invoice.id,
        invoice_number: @invoice.invoice_number,
        account_id: @account.id,
        patient_id: @patient.id
      },
      description: "Invoice #{@invoice.invoice_number}",
      receipt_email: @patient.email,
      automatic_payment_methods: { enabled: true }
    )
  end

  def create_payment_record(payment_intent)
    @account.payments.create!(
      invoice: @invoice,
      patient: @patient,
      amount_cents: @invoice.total_cents,
      status: "pending",
      stripe_payment_intent_id: payment_intent.id
    )
  end

  def success_result(payment, client_secret)
    Result.new(
      success?: true,
      payment: payment,
      client_secret: client_secret,
      error: nil
    )
  end

  def error_result(message)
    Result.new(
      success?: false,
      payment: nil,
      client_secret: nil,
      error: message
    )
  end
end
