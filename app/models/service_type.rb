class ServiceType < ApplicationRecord
  include AccountScoped

  CATEGORIES = %w[initial_exam adjustment extended rehabilitation consultation].freeze

  has_many :availability_blocks, dependent: :nullify
  has_many :appointments, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: :account_id }
  validates :category, presence: true, inclusion: { in: CATEGORIES }
  validates :duration_minutes, presence: true, numericality: { greater_than: 0 }
  validates :default_rate_cents, presence: true, numericality: { greater_than_or_equal_to: 0 }

  monetize :default_rate_cents, as: :default_rate

  scope :for_self_booking, -> { where(available_for_self_booking: true) }

  def total_duration
    duration_minutes + buffer_before_minutes.to_i + buffer_after_minutes.to_i
  end
end
