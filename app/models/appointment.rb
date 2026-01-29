class Appointment < ApplicationRecord
  include AccountScoped
  include AASM

  encrypts :internal_notes
  encrypts :cancellation_reason

  belongs_to :user
  belongs_to :client
  belongs_to :service_type
  has_one :clinical_note, dependent: :destroy
  has_one :invoice, dependent: :nullify

  validates :starts_at, presence: true
  validates :ends_at, presence: true
  validate :ends_after_starts
  validate :no_overlapping_appointments, on: :create

  scope :for_date_range, ->(start_date, end_date) {
    where("starts_at < ? AND ends_at > ?", end_date, start_date)
  }

  scope :upcoming, -> { where("starts_at > ?", Time.current).order(:starts_at) }
  scope :past, -> { where("ends_at < ?", Time.current).order(starts_at: :desc) }
  scope :today, -> {
    where(starts_at: Time.current.beginning_of_day..Time.current.end_of_day)
  }

  aasm column: :status do
    state :scheduled, initial: true
    state :confirmed
    state :in_progress
    state :completed
    state :cancelled
    state :no_show

    event :confirm do
      transitions from: :scheduled, to: :confirmed
    end

    event :start do
      transitions from: [:scheduled, :confirmed], to: :in_progress
    end

    event :complete do
      transitions from: :in_progress, to: :completed
      after do
        AuditLog.log(action: "appointment.completed", resource: self)
      end
    end

    event :cancel do
      transitions from: [:scheduled, :confirmed], to: :cancelled
      after do
        AuditLog.log(action: "appointment.cancelled", resource: self)
      end
    end

    event :mark_no_show do
      transitions from: [:scheduled, :confirmed], to: :no_show
      after do
        AuditLog.log(action: "appointment.no_show", resource: self)
      end
    end
  end

  def calendar_title
    client.calendar_identifier
  end

  def duration_minutes
    ((ends_at - starts_at) / 60).to_i
  end

  def invoice_display_name
    "#{calendar_title} - #{starts_at.strftime('%b %d, %Y')}"
  end

  private

  def ends_after_starts
    return unless starts_at && ends_at
    errors.add(:ends_at, "must be after start time") if ends_at <= starts_at
  end

  def no_overlapping_appointments
    return unless user && starts_at && ends_at

    overlapping = Appointment
      .where(user: user)
      .where.not(id: id)
      .where.not(status: [:cancelled, :no_show])
      .where("starts_at < ? AND ends_at > ?", ends_at, starts_at)

    errors.add(:base, "This time slot overlaps with another appointment") if overlapping.exists?
  end
end
