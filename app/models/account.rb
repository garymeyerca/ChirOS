class Account < ApplicationRecord
  encrypts :stripe_account_id

  COMPLIANCE_PROFILES = %w[hipaa_standard hipaa_strict state_specific].freeze
  ONBOARDING_STEPS = OnboardingStep::STEPS

  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :service_types, dependent: :destroy
  has_many :availability_blocks, dependent: :destroy
  has_many :patients, dependent: :destroy
  has_many :appointments, dependent: :destroy
  has_many :consents, dependent: :destroy
  has_many :clinical_notes, dependent: :destroy
  has_many :note_amendments, dependent: :destroy
  has_many :stripe_customers, dependent: :destroy
  has_many :invoices, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :audit_logs, dependent: :destroy
  has_many :onboarding_steps, dependent: :destroy
  has_many :booking_tokens, dependent: :destroy

  validates :name, presence: true
  validates :subdomain, presence: true, uniqueness: true,
    format: { with: /\A[a-z0-9]+(-[a-z0-9]+)*\z/, message: "must be lowercase alphanumeric with hyphens" }
  validates :timezone, presence: true
  validates :compliance_profile, inclusion: { in: COMPLIANCE_PROFILES }, allow_nil: true
  validates :reminder_hours_before, numericality: { greater_than: 0, less_than_or_equal_to: 168 }, allow_nil: true
  validates :self_booking_advance_days, numericality: { greater_than: 0, less_than_or_equal_to: 90 }, allow_nil: true
  validates :self_booking_minimum_notice_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  def time_zone
    ActiveSupport::TimeZone[timezone]
  end

  # Onboarding helpers
  def onboarding_completed?
    onboarding_completed_at.present?
  end

  def complete_onboarding!
    update!(onboarding_completed_at: Time.current, onboarding_step: "complete")
    AuditLog.log(action: "account.onboarding_completed", resource: self)
  end

  def current_onboarding_step
    onboarding_step || "welcome"
  end

  def advance_onboarding_step!(step_key)
    update!(onboarding_step: step_key)
  end

  def onboarding_progress_percentage
    return 100 if onboarding_completed?
    current_index = ONBOARDING_STEPS.index(current_onboarding_step) || 0
    ((current_index.to_f / ONBOARDING_STEPS.length) * 100).round
  end

  def find_or_initialize_onboarding_step(step_key)
    onboarding_steps.find_or_initialize_by(step_key: step_key)
  end

  # Self-booking helpers
  def self_booking_available?
    self_booking_enabled?
  end

  def minimum_booking_time
    self_booking_minimum_notice_hours.hours.from_now
  end

  def maximum_booking_time
    self_booking_advance_days.days.from_now
  end

  # Notification helpers
  def display_name_for_emails
    practice_display_name.presence || name
  end

  def reminder_lead_time
    reminder_hours_before.hours
  end
end
