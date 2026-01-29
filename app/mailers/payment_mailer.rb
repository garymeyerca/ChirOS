class PaymentMailer < ApplicationMailer
  def receipt(payment)
    @payment = payment
    @invoice = payment.invoice
    @account = payment.account
    @client = payment.client

    # PHI Protection: Use calendar identifier and receipt number, not client name
    @calendar_identifier = @client.calendar_identifier
    @receipt_number = payment.receipt_number
    @invoice_number = @invoice.invoice_number
    @amount = payment.amount.format
    @payment_date = payment.updated_at.in_time_zone(@account.timezone).strftime("%B %d, %Y")
    @practice_name = @account.display_name_for_emails

    mail(
      to: @client.email,
      from: from_address,
      reply_to: reply_to_address,
      subject: receipt_subject
    )
  end

  def invoice_notification(invoice, booking_token)
    @invoice = invoice
    @account = invoice.account
    @client = invoice.client
    @booking_token = booking_token

    @calendar_identifier = @client.calendar_identifier
    @invoice_number = invoice.invoice_number
    @amount = invoice.total.format
    @due_date = invoice.created_at.in_time_zone(@account.timezone).strftime("%B %d, %Y")
    @practice_name = @account.display_name_for_emails
    @payment_url = @booking_token.payment_url(host: default_host, invoice: @invoice)

    mail(
      to: @client.email,
      from: from_address,
      reply_to: reply_to_address,
      subject: invoice_subject
    )
  end

  private

  def from_address
    "noreply@therapyos.app"
  end

  def reply_to_address
    @account.reply_to_email.presence || from_address
  end

  def default_host
    "https://#{@account.subdomain}.therapyos.app"
  end

  # PHI Protection: Subject lines must NOT contain client names or service types
  def receipt_subject
    "Payment Receipt"
  end

  def invoice_subject
    "Invoice Available"
  end
end
