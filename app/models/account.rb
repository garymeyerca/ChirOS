class Account < ApplicationRecord
  encrypts :stripe_account_id

  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :service_types, dependent: :destroy
  has_many :availability_blocks, dependent: :destroy
  has_many :clients, dependent: :destroy
  has_many :appointments, dependent: :destroy
  has_many :consents, dependent: :destroy
  has_many :clinical_notes, dependent: :destroy
  has_many :note_amendments, dependent: :destroy
  has_many :stripe_customers, dependent: :destroy
  has_many :invoices, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :audit_logs, dependent: :destroy

  validates :name, presence: true
  validates :subdomain, presence: true, uniqueness: true,
    format: { with: /\A[a-z0-9]+(-[a-z0-9]+)*\z/, message: "must be lowercase alphanumeric with hyphens" }
  validates :timezone, presence: true

  def time_zone
    ActiveSupport::TimeZone[timezone]
  end
end
