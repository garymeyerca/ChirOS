class ConsentsController < ApplicationController
  before_action :set_patient

  def index
    @consents = @patient.consents.order(granted_at: :desc)
    authorize Consent
  end

  def new
    @consent = @patient.consents.build
    authorize @consent
  end

  def create
    @consent = @patient.consents.build(consent_params)
    @consent.account = current_account
    @consent.granted_at = Time.current
    @consent.ip_address = request.remote_ip
    authorize @consent

    if @consent.save
      AuditLog.log(action: "consent.granted", resource: @consent)
      redirect_to patient_path(@patient), notice: "Consent recorded successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_patient
    @patient = current_account.patients.find(params[:patient_id])
  end

  def consent_params
    params.require(:consent).permit(:consent_type, :document_version, :expires_at, :signature_data)
  end
end
