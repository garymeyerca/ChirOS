class OnboardingStep < ApplicationRecord
  include AccountScoped

  STEPS = %w[
    welcome
    practitioner_profile
    practice_details
    compliance_profile
    services_review
    first_patient
    complete
  ].freeze

  STATUSES = %w[pending in_progress completed skipped].freeze

  belongs_to :account

  validates :step_key, presence: true, inclusion: { in: STEPS }
  validates :step_key, uniqueness: { scope: :account_id }
  validates :status, presence: true, inclusion: { in: STATUSES }

  scope :pending, -> { where(status: "pending") }
  scope :completed, -> { where(status: "completed") }
  scope :skipped, -> { where(status: "skipped") }

  def complete!
    update!(status: "completed", completed_at: Time.current)
  end

  def skip!
    update!(status: "skipped", completed_at: Time.current)
  end

  def start!
    update!(status: "in_progress")
  end

  def completed?
    status == "completed"
  end

  def skipped?
    status == "skipped"
  end

  def finished?
    completed? || skipped?
  end

  def pending?
    status == "pending"
  end

  def self.step_index(step_key)
    STEPS.index(step_key) || 0
  end

  def self.next_step(current_step)
    current_index = step_index(current_step)
    STEPS[current_index + 1]
  end

  def self.previous_step(current_step)
    current_index = step_index(current_step)
    return nil if current_index.zero?
    STEPS[current_index - 1]
  end
end
