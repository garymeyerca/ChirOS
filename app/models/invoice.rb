class Invoice < ApplicationRecord
  include AccountScoped
  include SoftDeletable
  include AASM

  NUMBER_PREFIX = "INV".freeze

  encrypts :stripe_invoice_id

  STATUSES = %w[draft open paid void].freeze

  belongs_to :patient
  belongs_to :appointment, optional: true
  has_many :payments, dependent: :destroy

  validates :invoice_number, presence: true, uniqueness: { scope: :account_id }
  validates :subtotal_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :tax_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :total_cents, numericality: { greater_than_or_equal_to: 0 }

  monetize :subtotal_cents, as: :subtotal
  monetize :tax_cents, as: :tax
  monetize :total_cents, as: :total

  before_validation :generate_invoice_number, on: :create
  before_validation :calculate_total, if: :subtotal_cents_changed?

  aasm column: :status do
    state :draft, initial: true
    state :open
    state :paid
    state :void

    event :finalize_invoice do
      transitions from: :draft, to: :open
      after do
        AuditLog.log(action: "invoice.finalized", resource: self)
      end
    end

    event :mark_paid do
      transitions from: :open, to: :paid
      after do
        AuditLog.log(action: "invoice.paid", resource: self)
      end
    end

    event :void_invoice do
      transitions from: [:draft, :open], to: :void
      after do
        AuditLog.log(action: "invoice.voided", resource: self)
      end
    end
  end

  def balance_due_cents
    total_cents - payments.succeeded.sum(:amount_cents)
  end

  def balance_due
    Money.new(balance_due_cents)
  end

  def fully_paid?
    balance_due_cents <= 0
  end

  private

  def generate_invoice_number
    return if invoice_number.present?

    year = Time.current.year
    last_invoice = Invoice.unscoped.where(account_id: account_id)
                          .where("invoice_number LIKE ?", "#{NUMBER_PREFIX}-#{year}-%")
                          .order(created_at: :desc)
                          .first

    if last_invoice
      last_number = last_invoice.invoice_number.split("-").last.to_i
      self.invoice_number = "#{NUMBER_PREFIX}-#{year}-#{(last_number + 1).to_s.rjust(5, '0')}"
    else
      self.invoice_number = "#{NUMBER_PREFIX}-#{year}-00001"
    end
  end

  def calculate_total
    self.total_cents = subtotal_cents + tax_cents
  end
end
