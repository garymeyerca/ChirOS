class Payment < ApplicationRecord
  include AccountScoped

  encrypts :stripe_payment_intent_id
  encrypts :stripe_charge_id
  encrypts :last_four

  STATUSES = %w[pending processing succeeded failed refunded].freeze

  belongs_to :invoice
  belongs_to :client

  validates :amount_cents, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true, inclusion: { in: STATUSES }

  monetize :amount_cents, as: :amount

  scope :pending, -> { where(status: "pending") }
  scope :processing, -> { where(status: "processing") }
  scope :succeeded, -> { where(status: "succeeded") }
  scope :failed, -> { where(status: "failed") }
  scope :refunded, -> { where(status: "refunded") }

  after_save :check_invoice_paid, if: :saved_change_to_status?

  def succeeded?
    status == "succeeded"
  end

  def refunded?
    status == "refunded"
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

  private

  def check_invoice_paid
    return unless succeeded? && invoice.fully_paid?
    invoice.mark_paid! if invoice.may_mark_paid?
  end
end
