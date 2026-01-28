class Client < ApplicationRecord
  include AccountScoped
  include SoftDeletable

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

  private

  def generate_calendar_identifier
    return if calendar_identifier.present?

    loop do
      self.calendar_identifier = "C-#{SecureRandom.alphanumeric(6).upcase}"
      break unless self.class.exists?(account_id: account_id, calendar_identifier: calendar_identifier)
    end
  end
end
