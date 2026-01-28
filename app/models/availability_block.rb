class AvailabilityBlock < ApplicationRecord
  include AccountScoped

  belongs_to :user
  belongs_to :service_type, optional: true

  validates :starts_at, presence: true
  validates :ends_at, presence: true
  validate :ends_after_starts

  scope :for_date_range, ->(start_date, end_date) {
    where("starts_at < ? AND ends_at > ?", end_date, start_date)
  }

  scope :for_user, ->(user) { where(user: user) }

  def recurring?
    rrule.present?
  end

  def schedule
    return nil unless recurring?
    IceCube::Schedule.from_ical(rrule)
  end

  def occurrences_between(start_date, end_date)
    return [self] unless recurring?

    schedule.occurrences_between(start_date, end_date).map do |occurrence_start|
      duration = ends_at - starts_at
      OpenStruct.new(
        starts_at: occurrence_start,
        ends_at: occurrence_start + duration,
        user: user,
        service_type: service_type
      )
    end
  end

  private

  def ends_after_starts
    return unless starts_at && ends_at
    errors.add(:ends_at, "must be after start time") if ends_at <= starts_at
  end
end
