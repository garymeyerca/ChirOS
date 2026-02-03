class Consent < ApplicationRecord
  include AccountScoped

  encrypts :ip_address
  encrypts :signature_data

  CONSENT_TYPES = %w[treatment spinal_manipulation xray_imaging telehealth billing hipaa_notice assignment_of_benefits].freeze
  STATUSES = %w[active revoked expired].freeze

  belongs_to :patient

  validates :consent_type, presence: true, inclusion: { in: CONSENT_TYPES }
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :granted_at, presence: true

  scope :active, -> { where(status: "active") }
  scope :of_type, ->(type) { where(consent_type: type) }

  before_save :check_expiration

  def active?
    status == "active" && (expires_at.nil? || expires_at > Time.current)
  end

  def revoke!
    update!(status: "revoked", revoked_at: Time.current)
    AuditLog.log(action: "consent.revoked", resource: self)
  end

  private

  def check_expiration
    if expires_at.present? && expires_at <= Time.current && status == "active"
      self.status = "expired"
    end
  end
end
