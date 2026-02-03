class BookingToken < ApplicationRecord
  include AccountScoped

  PURPOSES = %w[booking payment].freeze

  belongs_to :patient
  has_many :appointments, dependent: :nullify

  validates :token, presence: true, uniqueness: true
  validates :purpose, presence: true, inclusion: { in: PURPOSES }
  validates :uses_count, numericality: { greater_than_or_equal_to: 0 }
  validates :max_uses, numericality: { greater_than: 0 }, allow_nil: true

  before_validation :generate_token, on: :create

  scope :active, -> { where(active: true) }
  scope :expired, -> { where("expires_at IS NOT NULL AND expires_at < ?", Time.current) }
  scope :valid_tokens, -> { active.where("expires_at IS NULL OR expires_at > ?", Time.current) }
  scope :for_booking, -> { where(purpose: "booking") }
  scope :for_payment, -> { where(purpose: "payment") }

  def valid_for_use?
    active? && !expired? && !max_uses_reached?
  end

  def expired?
    expires_at.present? && expires_at < Time.current
  end

  def max_uses_reached?
    max_uses.present? && uses_count >= max_uses
  end

  def record_use!
    increment!(:uses_count)
    deactivate! if max_uses_reached?
  end

  def deactivate!
    update!(active: false)
    AuditLog.log(action: "booking_token.deactivated", resource: self)
  end

  def reactivate!
    update!(active: true, uses_count: 0)
    AuditLog.log(action: "booking_token.reactivated", resource: self)
  end

  def booking_url(host:)
    "#{host}/book/#{token}"
  end

  def payment_url(host:, invoice:)
    "#{host}/pay/#{token}/invoice/#{invoice.id}"
  end

  private

  def generate_token
    return if token.present?

    loop do
      self.token = SecureRandom.urlsafe_base64(24)
      break unless self.class.exists?(token: token)
    end
  end
end
