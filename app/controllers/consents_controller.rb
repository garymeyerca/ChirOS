class ConsentsController < ApplicationController
  before_action :set_client

  def index
    @consents = @client.consents.order(granted_at: :desc)
    authorize Consent
  end

  def new
    @consent = @client.consents.build
    authorize @consent
  end

  def create
    @consent = @client.consents.build(consent_params)
    @consent.account = current_account
    @consent.granted_at = Time.current
    @consent.ip_address = request.remote_ip
    authorize @consent

    if @consent.save
      AuditLog.log(action: "consent.granted", resource: @consent)
      redirect_to client_path(@client), notice: "Consent recorded successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_client
    @client = current_account.clients.find(params[:client_id])
  end

  def consent_params
    params.require(:consent).permit(:consent_type, :document_version, :expires_at, :signature_data)
  end
end
