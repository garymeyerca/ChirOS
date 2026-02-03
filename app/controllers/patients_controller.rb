class PatientsController < ApplicationController
  before_action :set_patient, only: [:show, :edit, :update, :destroy]

  def index
    @patients = current_account.patients.order(:calendar_identifier)
    authorize Patient

    @patients = @patients.where(status: params[:status]) if params[:status].present?
  end

  def show
    authorize @patient
    @appointments = @patient.appointments.includes(:service_type).order(starts_at: :desc).limit(10)
    @consents = @patient.consents.order(granted_at: :desc)
  end

  def new
    @patient = current_account.patients.build
    authorize @patient
  end

  def create
    @patient = current_account.patients.build(patient_params)
    authorize @patient

    if @patient.save
      AuditLog.log(action: "patient.created", resource: @patient, metadata: { field_names: patient_params.keys })
      redirect_to @patient, notice: "Patient created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @patient
  end

  def update
    authorize @patient

    if @patient.update(patient_params)
      AuditLog.log(action: "patient.updated", resource: @patient, metadata: { field_names: patient_params.keys })
      redirect_to @patient, notice: "Patient updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @patient
    @patient.soft_delete!
    AuditLog.log(action: "patient.deleted", resource: @patient)
    redirect_to patients_path, notice: "Patient archived successfully."
  end

  private

  def set_patient
    @patient = current_account.patients.find(params[:id])
  end

  def patient_params
    params.require(:patient).permit(
      :first_name, :last_name, :email, :phone_number,
      :date_of_birth, :address, :jurisdiction, :status,
      :emergency_contact_name, :emergency_contact_phone,
      :emergency_contact_relationship
    )
  end
end
