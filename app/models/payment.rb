class Payment < ApplicationRecord
  include AccountScoped

  RECEIPT_PREFIX = "RCP-".freeze

  encrypts :stripe_payment_intent_id
  encrypts :stripe_charge_id
  encrypts :last_four

  STATUSES = %w[pending processing succeeded failed refunded].freeze

  belongs_to :invoice
  belongs_to :patient

  validates :amount_cents, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :receipt_number, uniqueness: true, allow_nil: true

  monetize :amount_cents, as: :amount

  before_create :generate_receipt_number

  scope :pending, -> { where(status: "pending") }
  scope :processing, -> { where(status: "processing") }
  scope :succeeded, -> { where(status: "succeeded") }
  scope :failed, -> { where(status: "failed") }
  scope :refunded, -> { where(status: "refunded") }
  scope :needs_receipt, -> { succeeded.where(receipt_sent_at: nil) }

  after_save :check_invoice_paid, if: :saved_change_to_status?

  def succeeded?
    status == "succeeded"
  end

  def refunded?
    status == "refunded"
  end

  def processing?
    status == "processing"
  end

  def mark_processing!
    update!(status: "processing")
    AuditLog.log(action: "payment.processing", resource: self)
  end

  def mark_succeeded!
    update!(status: "succeeded")
    AuditLog.log(action: "payment.succeeded", resource: self)
  end

  def mark_failed!
    update!(status: "failed")
    AuditLog.log(action: "payment.failed", resource: self)
  end

  def refund!
    update!(status: "refunded")
    AuditLog.log(action: "payment.refunded", resource: self)
  end

  def receipt_sent?
    receipt_sent_at.present?
  end

  def mark_receipt_sent!
    update!(receipt_sent_at: Time.current)
  end

  def receipt_due?
    succeeded? && !receipt_sent?
  end

  private

  def check_invoice_paid
    return unless succeeded? && invoice.fully_paid?
    invoice.mark_paid! if invoice.may_mark_paid?
  end

  def generate_receipt_number
    return if receipt_number.present?

    loop do
      self.receipt_number = "#{RECEIPT_PREFIX}#{SecureRandom.alphanumeric(8).upcase}"
      break unless self.class.exists?(receipt_number: receipt_number)
    end
  end
end
