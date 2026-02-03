class Patient < ApplicationRecord
  include AccountScoped
  include SoftDeletable

  CALENDAR_ID_PREFIX = "P-".freeze

  encrypts :first_name
  encrypts :last_name
  encrypts :phone_number
  encrypts :date_of_birth
  encrypts :address
  encrypts :emergency_contact_name
  encrypts :emergency_contact_phone
  encrypts :emergency_contact_relationship
  encrypts :email, deterministic: true

  STATUSES = %w[active inactive discharged].freeze

  has_many :appointments, dependent: :destroy
  has_many :consents, dependent: :destroy
  has_many :stripe_customers, dependent: :destroy
  has_many :invoices, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :booking_tokens, dependent: :destroy

  validates :calendar_identifier, presence: true, uniqueness: { scope: :account_id }
  validates :status, presence: true, inclusion: { in: STATUSES }

  before_validation :generate_calendar_identifier, on: :create

  scope :active, -> { where(status: "active") }
  scope :inactive, -> { where(status: "inactive") }

  def full_name
    [first_name, last_name].compact.join(" ")
  end

  def display_name
    calendar_identifier
  end

  def active?
    status == "active"
  end

  def has_email?
    email.present?
  end

  def active_booking_token
    booking_tokens.valid_tokens.for_booking.first
  end

  def create_booking_token!(expires_in: 30.days, max_uses: nil)
    booking_tokens.create!(
      purpose: "booking",
      expires_at: expires_in.from_now,
      max_uses: max_uses
    )
  end

  def create_payment_token!(expires_in: 7.days, max_uses: 1)
    booking_tokens.create!(
      purpose: "payment",
      expires_at: expires_in.from_now,
      max_uses: max_uses
    )
  end

  private

  def generate_calendar_identifier
    return if calendar_identifier.present?

    loop do
      self.calendar_identifier = "#{CALENDAR_ID_PREFIX}#{SecureRandom.alphanumeric(6).upcase}"
      break unless self.class.exists?(account_id: account_id, calendar_identifier: calendar_identifier)
    end
  end
end
