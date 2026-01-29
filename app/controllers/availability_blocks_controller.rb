class AvailabilityBlocksController < ApplicationController
  before_action :set_availability_block, only: [:edit, :update, :destroy]

  def index
    @availability_blocks = policy_scope(AvailabilityBlock).includes(:user, :service_type).order(:starts_at)
    authorize AvailabilityBlock

    @start_of_week = Date.current.beginning_of_week(:sunday)
    @end_of_week = @start_of_week + 6.days

    @weekly_blocks = @availability_blocks.for_date_range(@start_of_week.beginning_of_day, @end_of_week.end_of_day)
    @practitioners = current_account.users.joins(:memberships).where(memberships: { role: [:owner, :admin, :practitioner] }).distinct
  end

  def new
    @availability_block = current_account.availability_blocks.build(user: current_user)
    authorize @availability_block
    @service_types = current_account.service_types.order(:name)
    @practitioners = available_practitioners
  end

  def create
    @availability_block = current_account.availability_blocks.build(availability_block_params)
    @availability_block.user ||= current_user
    authorize @availability_block

    if @availability_block.save
      AuditLog.log(action: "availability_block.created", resource: @availability_block)
      redirect_to availability_blocks_path, notice: "Availability block created successfully."
    else
      @service_types = current_account.service_types.order(:name)
      @practitioners = available_practitioners
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @availability_block
    @service_types = current_account.service_types.order(:name)
    @practitioners = available_practitioners
  end

  def update
    authorize @availability_block

    if @availability_block.update(availability_block_params)
      AuditLog.log(action: "availability_block.updated", resource: @availability_block)
      redirect_to availability_blocks_path, notice: "Availability block updated successfully."
    else
      @service_types = current_account.service_types.order(:name)
      @practitioners = available_practitioners
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @availability_block
    @availability_block.destroy
    AuditLog.log(action: "availability_block.deleted", resource: @availability_block)
    redirect_to availability_blocks_path, notice: "Availability block deleted successfully."
  end

  private

  def set_availability_block
    @availability_block = current_account.availability_blocks.find(params[:id])
  end

  def available_practitioners
    current_account.users.joins(:memberships).where(memberships: { role: [:owner, :admin, :practitioner] }).distinct.order(:email_address)
  end

  def availability_block_params
    permitted = [:starts_at, :ends_at, :rrule, :service_type_id]
    permitted << :user_id if policy(AvailabilityBlock).manage_all?
    params.require(:availability_block).permit(permitted)
  end
end
