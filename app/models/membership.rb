class Membership < ApplicationRecord
  ROLES = %w[owner admin practitioner staff billing].freeze

  belongs_to :user
  belongs_to :account

  validates :role, presence: true, inclusion: { in: ROLES }
  validates :user_id, uniqueness: { scope: :account_id }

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
end
