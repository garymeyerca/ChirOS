class ServiceTypesController < ApplicationController
  before_action :set_service_type, only: [:show, :edit, :update, :destroy]

  def index
    @service_types = current_account.service_types.order(:name)
    authorize ServiceType
  end

  def show
    authorize @service_type
  end

  def new
    @service_type = current_account.service_types.build
    authorize @service_type
  end

  def create
    @service_type = current_account.service_types.build(service_type_params)
    authorize @service_type

    if @service_type.save
      AuditLog.log(action: "service_type.created", resource: @service_type)
      redirect_to service_types_path, notice: "Service type created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @service_type
  end

  def update
    authorize @service_type

    if @service_type.update(service_type_params)
      AuditLog.log(action: "service_type.updated", resource: @service_type)
      redirect_to service_types_path, notice: "Service type updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @service_type
    @service_type.destroy
    AuditLog.log(action: "service_type.deleted", resource: @service_type)
    redirect_to service_types_path, notice: "Service type deleted successfully."
  end

  private

  def set_service_type
    @service_type = current_account.service_types.find(params[:id])
  end

  def service_type_params
    params.require(:service_type).permit(
      :name, :category, :duration_minutes, :buffer_before_minutes,
      :buffer_after_minutes, :default_rate_cents, :available_for_self_booking
    )
  end
end
