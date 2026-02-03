class Appointment < ApplicationRecord
  include AccountScoped
  include AASM

  encrypts :internal_notes
  encrypts :cancellation_reason

  belongs_to :user
  belongs_to :patient
  belongs_to :service_type
  belongs_to :approved_by, class_name: "User", optional: true
  belongs_to :booking_token, optional: true
  has_one :clinical_note, dependent: :destroy
  has_one :invoice, dependent: :nullify

  validates :starts_at, presence: true
  validates :ends_at, presence: true
  validates :cancellation_reason, length: { maximum: 500 }, allow_blank: true
  validate :ends_after_starts
  validate :no_overlapping_appointments, on: :create

  before_create :generate_reminder_token

  scope :for_date_range, ->(start_date, end_date) {
    where("starts_at < ? AND ends_at > ?", end_date, start_date)
  }

  scope :upcoming, -> { where("starts_at > ?", Time.current).order(:starts_at) }
  scope :past, -> { where("ends_at < ?", Time.current).order(starts_at: :desc) }
  scope :today, -> {
    where(starts_at: Time.current.beginning_of_day..Time.current.end_of_day)
  }

  scope :needs_reminder, ->(hours_before) {
    reminder_window_start = Time.current
    reminder_window_end = Time.current + hours_before.hours
    where(status: [:scheduled, :confirmed])
      .where(reminder_sent_at: nil)
      .where(starts_at: reminder_window_start..reminder_window_end)
  }

  scope :pending_approval, -> { where(status: "pending_approval") }
  scope :self_booked, -> { where.not(booking_token_id: nil) }

  aasm column: :status do
    state :scheduled, initial: true
    state :pending_approval
    state :confirmed
    state :in_progress
    state :completed
    state :cancelled
    state :no_show
    state :rejected

    event :submit_for_approval do
      transitions from: :scheduled, to: :pending_approval
      after do
        AuditLog.log(action: "appointment.submitted_for_approval", resource: self)
      end
    end

    event :approve do
      transitions from: :pending_approval, to: :scheduled
      after do |user|
        update!(approved_at: Time.current, approved_by: user)
        AuditLog.log(action: "appointment.approved", resource: self)
      end
    end

    event :reject do
      transitions from: :pending_approval, to: :rejected
      after do
        AuditLog.log(action: "appointment.rejected", resource: self)
      end
    end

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
      transitions from: [:scheduled, :confirmed, :pending_approval], to: :cancelled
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
    patient.calendar_identifier
  end

  def duration_minutes
    ((ends_at - starts_at) / 60).to_i
  end

  def invoice_display_name
    "#{calendar_title} - #{starts_at.strftime('%b %d, %Y')}"
  end

  def self_booked?
    booking_token_id.present?
  end

  def awaiting_approval?
    pending_approval?
  end

  def reminder_due?(hours_before = nil)
    hours_before ||= account.reminder_hours_before
    return false if reminder_sent_at.present?
    return false unless [:scheduled, :confirmed].include?(status.to_sym)
    starts_at <= Time.current + hours_before.hours
  end

  def mark_reminder_sent!
    update!(reminder_sent_at: Time.current)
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
      .where.not(status: [:cancelled, :no_show, :rejected])
      .where("starts_at < ? AND ends_at > ?", ends_at, starts_at)

    errors.add(:base, "This time slot overlaps with another appointment") if overlapping.exists?
  end

  def generate_reminder_token
    return if reminder_token.present?

    loop do
      self.reminder_token = SecureRandom.urlsafe_base64(16)
      break unless self.class.exists?(reminder_token: reminder_token)
    end
  end
end
