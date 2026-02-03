module Public
  class BookingsController < BaseController
    before_action :check_booking_enabled
    before_action :set_service_type, only: [:availability, :confirm, :create]
    before_action :set_selected_slot, only: [:confirm, :create]

    def show
      @service_types = current_account.service_types
        .where(available_for_self_booking: true)
        .order(:name)
    end

    def availability
      @date = params[:date]&.to_date || Date.current
      @start_date = @date.beginning_of_week
      @end_date = @date.end_of_week

      calculator = AvailabilitySlotCalculator.new(
        account: current_account,
        service_type: @service_type,
        date_range: @start_date..@end_date
      )

      @slots_by_date = calculator.available_slots_by_date
    end

    def confirm
      # Show confirmation page before booking
    end

    def create
      result = SelfBookingCreator.new(
        booking_token: @booking_token,
        service_type: @service_type,
        starts_at: @starts_at
      ).call

      if result.success?
        @appointment = result.appointment

        # Send notification to practitioner if approval required
        if @appointment.pending_approval?
          AppointmentMailer.pending_approval_notification(@appointment).deliver_later
        else
          AppointmentMailer.booking_confirmed(@appointment).deliver_later if current_patient.has_email?
        end

        redirect_to public_booking_confirmation_path(
          token: @token,
          appointment_id: @appointment.id
        )
      else
        flash.now[:alert] = result.error
        @service_types = current_account.service_types.where(available_for_self_booking: true)
        render :show, status: :unprocessable_entity
      end
    end

    def confirmation
      @appointment = current_account.appointments
        .where(patient: current_patient)
        .find_by(id: params[:appointment_id])

      redirect_to public_booking_path(token: @token) unless @appointment
    end

    private

    def check_booking_enabled
      render_booking_disabled unless current_account.self_booking_available?
    end

    def set_service_type
      @service_type = current_account.service_types.find(params[:service_type_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to public_booking_path(token: @token), alert: "Service not found"
    end

    def set_selected_slot
      @starts_at = Time.zone.parse(params[:starts_at])
    rescue ArgumentError, TypeError
      redirect_to public_booking_availability_path(token: @token, service_type_id: @service_type.id),
        alert: "Invalid time slot selected"
    end
  end
end
