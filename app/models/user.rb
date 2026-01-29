class User < ApplicationRecord
  MAX_FAILED_ATTEMPTS = 5
  LOCKOUT_DURATION = 30.minutes

  has_secure_password
  validates :password, length: { minimum: 8 }, if: -> { password.present? }

  has_many :sessions, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :accounts, through: :memberships
  has_many :availability_blocks, dependent: :destroy
  has_many :appointments, dependent: :destroy
  has_many :authored_clinical_notes, class_name: "ClinicalNote", foreign_key: :author_id, dependent: :destroy
  has_many :authored_amendments, class_name: "NoteAmendment", foreign_key: :author_id, dependent: :destroy
  has_many :audit_logs, dependent: :nullify

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  scope :practitioners, ->(account) {
    joins(:memberships)
      .where(memberships: { account_id: account.id, role: [:owner, :admin, :practitioner] })
      .distinct
  }

  def locked?
    locked_at.present? && locked_at > LOCKOUT_DURATION.ago
  end

  def lock!
    update!(locked_at: Time.current)
  end

  def unlock!
    update!(locked_at: nil, failed_login_attempts: 0)
  end

  def record_failed_login!
    increment!(:failed_login_attempts)
    lock! if failed_login_attempts >= MAX_FAILED_ATTEMPTS
  end

  def record_successful_login!
    update!(failed_login_attempts: 0, locked_at: nil, last_activity_at: Time.current)
  end

  def current_account
    Current.account || accounts.first
  end

  def role_in(account)
    memberships.find_by(account: account)&.role
  end

  def has_role?(role, account = current_account)
    role_in(account) == role.to_s
  end

  def owner_of?(account)
    has_role?(:owner, account)
  end

  def admin_of?(account)
    has_role?(:admin, account) || owner_of?(account)
  end
end
