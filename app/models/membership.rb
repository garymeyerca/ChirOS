class Membership < ApplicationRecord
  ROLES = %w[owner admin practitioner staff billing].freeze

  LICENSE_TYPES = %w[
    LCSW
    LMFT
    LPC
    LPCC
    PhD
    PsyD
    LMHC
    LCPC
    LSW
    MSW
    MD
    NP
    Other
  ].freeze

  US_STATES = %w[
    AL AK AZ AR CA CO CT DE FL GA HI ID IL IN IA KS KY LA ME MD
    MA MI MN MS MO MT NE NV NH NJ NM NY NC ND OH OK OR PA RI SC
    SD TN TX UT VT VA WA WV WI WY DC PR VI GU AS MP
  ].freeze

  encrypts :license_number
  encrypts :npi_number

  belongs_to :user
  belongs_to :account

  validates :role, presence: true, inclusion: { in: ROLES }
  validates :user_id, uniqueness: { scope: :account_id }
  validates :license_type, inclusion: { in: LICENSE_TYPES }, allow_blank: true
  validates :license_state, inclusion: { in: US_STATES }, allow_blank: true
  validates :npi_number, format: { with: /\A\d{10}\z/, message: "must be 10 digits" }, allow_blank: true

  def owner?
    role == "owner"
  end

  def admin?
    role == "admin" || owner?
  end

  def practitioner?
    role == "practitioner"
  end

  def staff?
    role == "staff"
  end

  def billing?
    role == "billing"
  end

  def can?(permission)
    return true if admin?
    permissions[permission.to_s] == true
  end

  def has_credentials?
    license_number.present? && license_type.present? && license_state.present?
  end

  def license_expired?
    license_expiry.present? && license_expiry < Date.current
  end

  def license_expiring_soon?
    return false unless license_expiry.present?
    license_expiry <= 90.days.from_now.to_date && !license_expired?
  end

  def credential_summary
    return nil unless has_credentials?
    "#{license_type} - #{license_state}"
  end
end
