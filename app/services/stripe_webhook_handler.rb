class StripeWebhookHandler
  HANDLED_EVENTS = %w[
    invoice.paid
    invoice.payment_failed
    payment_intent.processing
    payment_intent.succeeded
    charge.refunded
  ].freeze

  def initialize(event)
    @event = event
    @stripe_event_id = event.id
    @event_type = event.type
  end

  def process
    return { status: :ignored, message: "Unhandled event type" } unless HANDLED_EVENTS.include?(@event_type)
    return { status: :duplicate, message: "Event already processed" } if already_processed?

    ActiveRecord::Base.transaction do
      create_webhook_record
      handle_event
    end

    { status: :processed, message: "Event processed successfully" }
  rescue => e
    Rails.logger.error("Stripe webhook error: #{e.message}")
    { status: :error, message: e.message }
  end

  private

  def already_processed?
    WebhookEvent.exists?(stripe_event_id: @stripe_event_id)
  end

  def create_webhook_record
    WebhookEvent.create!(
      stripe_event_id: @stripe_event_id,
      event_type: @event_type,
      processed_at: Time.current
    )
  end

  def handle_event
    case @event_type
    when "invoice.paid"
      handle_invoice_paid
    when "invoice.payment_failed"
      handle_invoice_payment_failed
    when "payment_intent.processing"
      handle_payment_intent_processing
    when "payment_intent.succeeded"
      handle_payment_intent_succeeded
    when "charge.refunded"
      handle_charge_refunded
    end
  end

  def handle_invoice_paid
    stripe_invoice_id = @event.data.object.id

    invoice = Invoice.find_by(stripe_invoice_id: stripe_invoice_id)
    return unless invoice

    invoice.mark_paid! if invoice.may_mark_paid?
  end

  def handle_invoice_payment_failed
    stripe_invoice_id = @event.data.object.id

    invoice = Invoice.find_by(stripe_invoice_id: stripe_invoice_id)
    return unless invoice

    AuditLog.log(action: "invoice.payment_failed", resource: invoice)
  end

  def handle_payment_intent_processing
    payment_intent = @event.data.object

    payment = Payment.find_by(stripe_payment_intent_id: payment_intent.id)
    return unless payment

    payment.mark_processing!
  end

  def handle_payment_intent_succeeded
    payment_intent = @event.data.object

    payment = Payment.find_by(stripe_payment_intent_id: payment_intent.id)
    return unless payment

    payment.update!(
      status: "succeeded",
      stripe_charge_id: payment_intent.latest_charge,
      last_four: extract_last_four(payment_intent)
    )

    # Enqueue receipt email job
    PaymentReceiptJob.perform_later(payment.id)
  end

  def handle_charge_refunded
    charge = @event.data.object

    payment = Payment.find_by(stripe_charge_id: charge.id)
    return unless payment

    payment.refund!
  end

  def extract_last_four(payment_intent)
    payment_intent.payment_method_details&.card&.last4
  rescue
    nil
  end
end
