class PaymentReceiptJob < ApplicationJob
  queue_as :default

  # Retry once if there's a transient error
  retry_on StandardError, wait: 5.minutes, attempts: 2

  # Don't retry if the record is gone
  discard_on ActiveRecord::RecordNotFound

  def perform(payment_id)
    payment = Payment.find(payment_id)

    # Idempotency: skip if already sent
    return if payment.receipt_sent_at.present?

    # Only send receipts for succeeded payments
    return unless payment.succeeded?

    # Skip if client has no email
    return unless payment.client.has_email?

    # Skip if account has disabled receipts
    return unless payment.account.send_payment_receipts?

    ActiveRecord::Base.transaction do
      PaymentMailer.receipt(payment).deliver_now
      payment.mark_receipt_sent!

      AuditLog.log(
        action: "payment.receipt_sent",
        resource: payment,
        metadata: {
          recipient: payment.client.calendar_identifier,
          receipt_number: payment.receipt_number
        }
      )
    end
  rescue => e
    Rails.logger.error("Failed to send receipt for payment #{payment_id}: #{e.message}")
    raise # Re-raise to trigger retry
  end
end
