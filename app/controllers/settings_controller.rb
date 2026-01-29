class SettingsController < ApplicationController
  before_action :set_account

  def show
    authorize :settings, :show?
  end

  def update
    authorize :settings, :update?

    if @account.update(account_params)
      AuditLog.log(action: "account.settings_updated", resource: @account)
      redirect_to settings_path, notice: "Settings updated successfully."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def set_account
    @account = current_account
  end

  def account_params
    params.require(:account).permit(
      :name,
      :practice_display_name,
      :reply_to_email,
      :timezone,
      :send_appointment_reminders,
      :reminder_hours_before,
      :self_booking_enabled,
      :self_booking_requires_approval,
      :self_booking_advance_days,
      :self_booking_minimum_notice_hours,
      :send_payment_receipts
    )
  end
end
