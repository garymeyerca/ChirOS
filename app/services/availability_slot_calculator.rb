class AvailabilitySlotCalculator
  SLOT_INTERVAL_MINUTES = 15

  def initialize(account:, user: nil, service_type: nil, date_range:)
    @account = account
    @user = user
    @service_type = service_type
    @start_date = date_range.begin
    @end_date = date_range.end
  end

  def available_slots
    slots = []

    practitioners.each do |practitioner|
      practitioner_slots = calculate_slots_for_practitioner(practitioner)
      slots.concat(practitioner_slots)
    end

    slots.sort_by { |slot| [slot[:starts_at], slot[:user_id]] }
  end

  def available_slots_by_date
    available_slots.group_by { |slot| slot[:starts_at].to_date }
  end

  private

  def practitioners
    if @user
      [@user]
    else
      @account.users.joins(:memberships)
        .where(memberships: { account_id: @account.id, role: ["owner", "practitioner"] })
        .distinct
    end
  end

  def calculate_slots_for_practitioner(practitioner)
    availability_blocks = fetch_availability_blocks(practitioner)
    existing_appointments = fetch_existing_appointments(practitioner)

    slots = []

    availability_blocks.each do |block|
      block_slots = generate_slots_from_block(block, practitioner)
      available = remove_conflicting_slots(block_slots, existing_appointments)
      slots.concat(available)
    end

    slots
  end

  def fetch_availability_blocks(practitioner)
    blocks = @account.availability_blocks
      .for_user(practitioner)
      .for_date_range(@start_date, @end_date)

    # Expand recurring blocks
    expanded_blocks = []
    blocks.each do |block|
      if block.recurring?
        expanded_blocks.concat(block.occurrences_between(@start_date, @end_date))
      else
        expanded_blocks << block
      end
    end

    # Filter by service type if specified
    if @service_type
      expanded_blocks.select! do |block|
        block.service_type.nil? || block.service_type_id == @service_type.id
      end
    end

    expanded_blocks
  end

  def fetch_existing_appointments(practitioner)
    @account.appointments
      .where(user: practitioner)
      .where.not(status: [:cancelled, :no_show, :rejected])
      .for_date_range(@start_date, @end_date)
      .includes(:service_type)
  end

  def generate_slots_from_block(block, practitioner)
    slots = []
    duration = service_duration_minutes
    buffer_before = service_buffer_before
    buffer_after = service_buffer_after

    current_time = block.starts_at
    block_end = block.ends_at

    while current_time + duration.minutes <= block_end
      slot_end = current_time + duration.minutes

      # Only include future slots that meet minimum notice requirement
      if current_time > minimum_booking_time
        slots << {
          user_id: practitioner.id,
          user_name: practitioner.email_address,
          starts_at: current_time,
          ends_at: slot_end,
          duration_minutes: duration,
          service_type_id: @service_type&.id
        }
      end

      # Advance by slot interval
      current_time += SLOT_INTERVAL_MINUTES.minutes
    end

    slots
  end

  def remove_conflicting_slots(slots, appointments)
    slots.reject do |slot|
      appointments.any? do |appt|
        # Check for overlap including buffers
        slot_with_buffer_start = slot[:starts_at] - service_buffer_before.minutes
        slot_with_buffer_end = slot[:ends_at] + service_buffer_after.minutes

        appt_with_buffer_start = appt.starts_at - (appt.service_type&.buffer_before_minutes || 0).minutes
        appt_with_buffer_end = appt.ends_at + (appt.service_type&.buffer_after_minutes || 0).minutes

        # Overlap check: slot starts before appt ends AND slot ends after appt starts
        slot_with_buffer_start < appt_with_buffer_end && slot_with_buffer_end > appt_with_buffer_start
      end
    end
  end

  def service_duration_minutes
    @service_type&.duration_minutes || 50
  end

  def service_buffer_before
    @service_type&.buffer_before_minutes || 0
  end

  def service_buffer_after
    @service_type&.buffer_after_minutes || 10
  end

  def minimum_booking_time
    @account.minimum_booking_time
  end
end
