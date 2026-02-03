class AppointmentsController < ApplicationController
  before_action :set_appointment, only: [:show, :edit, :update, :destroy, :confirm, :start, :complete, :cancel, :approve, :reject]

  def index
    @appointments = current_account.appointments
                      .includes(:patient, :service_type, :user)
                      .order(:starts_at)
    authorize Appointment

    @appointments = filter_appointments(@appointments)
  end

  def pending_approval
    @appointments = current_account.appointments
                      .pending_approval
                      .includes(:patient, :service_type, :user)
                      .order(:starts_at)
    authorize Appointment
  end

  def show
    authorize @appointment
  end

  def new
    @appointment = current_account.appointments.build
    @appointment.user = Current.user
    authorize @appointment
  end

  def create
    @appointment = current_account.appointments.build(appointment_params)
    authorize @appointment

    if @appointment.save
      AuditLog.log(action: "appointment.created", resource: @appointment)
      redirect_to @appointment, notice: "Appointment scheduled successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @appointment
  end

  def update
    authorize @appointment

    if @appointment.update(appointment_params)
      AuditLog.log(action: "appointment.updated", resource: @appointment)
      redirect_to @appointment, notice: "Appointment updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @appointment
    @appointment.destroy
    AuditLog.log(action: "appointment.deleted", resource: @appointment)
    redirect_to appointments_path, notice: "Appointment deleted successfully."
  end

  def confirm
    authorize @appointment
    @appointment.confirm!
    redirect_to @appointment, notice: "Appointment confirmed."
  end

  def start
    authorize @appointment
    @appointment.start!
    redirect_to @appointment, notice: "Appointment started."
  end

  def complete
    authorize @appointment
    @appointment.complete!
    redirect_to @appointment, notice: "Appointment completed."
  end

  def cancel
    authorize @appointment
    @appointment.update(cancellation_reason: params[:cancellation_reason])
    @appointment.cancel!
    redirect_to appointments_path, notice: "Appointment cancelled."
  end

  def approve
    authorize @appointment
    @appointment.approve!(Current.user)

    # Send confirmation to client
    if @appointment.patient.has_email?
      AppointmentMailer.booking_confirmed(@appointment).deliver_later
    end

    redirect_to @appointment, notice: "Appointment approved."
  end

  def reject
    authorize @appointment
    @appointment.reject!
    redirect_to pending_approval_appointments_path, notice: "Appointment request rejected."
  end

  private

  def set_appointment
    @appointment = current_account.appointments.find(params[:id])
  end

  def appointment_params
    params.require(:appointment).permit(
      :user_id, :patient_id, :service_type_id,
      :starts_at, :ends_at, :internal_notes
    )
  end

  def filter_appointments(appointments)
    if params[:start_date].present? && params[:end_date].present?
      begin
        start_date = Time.zone.parse(params[:start_date])
        end_date = Time.zone.parse(params[:end_date])
        appointments = appointments.for_date_range(start_date, end_date) if start_date && end_date
      rescue ArgumentError
        flash.now[:alert] = "Invalid date format provided"
      end
    end

    appointments = appointments.where(status: params[:status]) if params[:status].present?
    appointments = appointments.where(user_id: params[:user_id]) if params[:user_id].present?

    appointments
  end
end
