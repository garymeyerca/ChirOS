class ClientsController < ApplicationController
  before_action :set_client, only: [:show, :edit, :update, :destroy]

  def index
    @clients = current_account.clients.order(:calendar_identifier)
    authorize Client

    @clients = @clients.where(status: params[:status]) if params[:status].present?
  end

  def show
    authorize @client
    @appointments = @client.appointments.includes(:service_type).order(starts_at: :desc).limit(10)
    @consents = @client.consents.order(granted_at: :desc)
  end

  def new
    @client = current_account.clients.build
    authorize @client
  end

  def create
    @client = current_account.clients.build(client_params)
    authorize @client

    if @client.save
      AuditLog.log(action: "client.created", resource: @client, metadata: { field_names: client_params.keys })
      redirect_to @client, notice: "Client created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @client
  end

  def update
    authorize @client

    if @client.update(client_params)
      AuditLog.log(action: "client.updated", resource: @client, metadata: { field_names: client_params.keys })
      redirect_to @client, notice: "Client updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @client
    @client.soft_delete!
    AuditLog.log(action: "client.deleted", resource: @client)
    redirect_to clients_path, notice: "Client archived successfully."
  end

  private

  def set_client
    @client = current_account.clients.find(params[:id])
  end

  def client_params
    params.require(:client).permit(
      :first_name, :last_name, :email, :phone_number,
      :date_of_birth, :address, :jurisdiction, :status,
      :emergency_contact_name, :emergency_contact_phone,
      :emergency_contact_relationship
    )
  end
end
