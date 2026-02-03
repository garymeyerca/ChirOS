class SelfBookingCreator
  Result = Struct.new(:success?, :appointment, :error, keyword_init: true)

  def initialize(booking_token:, service_type:, starts_at:, user: nil)
    @booking_token = booking_token
    @service_type = service_type
    @starts_at = starts_at
    @user = user
  end

  def call
    return error_result("Invalid or expired booking link") unless valid_token?
    return error_result("Self-booking is not enabled") unless self_booking_enabled?
    return error_result("This service is not available for online booking") unless service_available?
    return error_result("This time slot is no longer available") unless slot_available?
    return error_result("Booking time is too soon") if too_soon?
    return error_result("Booking time is too far in advance") if too_far_in_advance?

    ActiveRecord::Base.transaction do
      appointment = create_appointment
      @booking_token.record_use!

      AuditLog.log(action: "appointment.self_booked", resource: appointment)

      success_result(appointment)
    end
  rescue ActiveRecord::RecordInvalid => e
    error_result(e.message)
  rescue => e
    Rails.logger.error("Self-booking error: #{e.message}")
    error_result("An error occurred while booking. Please try again.")
  end

  private

  def valid_token?
    @booking_token&.valid_for_use?
  end

  def self_booking_enabled?
    account.self_booking_available?
  end

  def service_available?
    @service_type&.available_for_self_booking?
  end

  def slot_available?
    calculator = AvailabilitySlotCalculator.new(
      account: account,
      user: @user,
      service_type: @service_type,
      date_range: @starts_at.to_date..@starts_at.to_date
    )

    calculator.available_slots.any? do |slot|
      slot[:starts_at] == @starts_at &&
        (@user.nil? || slot[:user_id] == @user.id)
    end
  end

  def too_soon?
    @starts_at < account.minimum_booking_time
  end

  def too_far_in_advance?
    @starts_at > account.maximum_booking_time
  end

  def create_appointment
    ends_at = @starts_at + @service_type.duration_minutes.minutes
    requires_approval = account.self_booking_requires_approval?

    appointment = account.appointments.new(
      patient: client,
      user: selected_practitioner,
      service_type: @service_type,
      starts_at: @starts_at,
      ends_at: ends_at,
      booking_token: @booking_token,
      requires_approval: requires_approval,
      status: requires_approval ? "pending_approval" : "scheduled"
    )

    appointment.save!
    appointment
  end

  def selected_practitioner
    return @user if @user

    # Find the first available practitioner for this slot
    calculator = AvailabilitySlotCalculator.new(
      account: account,
      service_type: @service_type,
      date_range: @starts_at.to_date..@starts_at.to_date
    )

    slot = calculator.available_slots.find { |s| s[:starts_at] == @starts_at }
    User.find(slot[:user_id]) if slot
  end

  def patient
    @booking_token.patient
  end

  def account
    @booking_token.account
  end

  def success_result(appointment)
    Result.new(success?: true, appointment: appointment, error: nil)
  end

  def error_result(message)
    Result.new(success?: false, appointment: nil, error: message)
  end
end
