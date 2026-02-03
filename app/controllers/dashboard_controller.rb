class DashboardController < ApplicationController
  before_action :redirect_to_onboarding_if_needed

  def show
    @today_appointments = current_account.appointments
                            .includes(:patient, :service_type)
                            .today
                            .order(:starts_at)
    @upcoming_appointments = current_account.appointments
                              .includes(:patient, :service_type)
                              .upcoming
                              .limit(5)
    @pending_approval_count = current_account.appointments.pending_approval.count
    @show_onboarding_banner = !current_account.onboarding_completed?
  end

  private

  def redirect_to_onboarding_if_needed
    if !current_account.onboarding_completed? && current_account.current_onboarding_step == "welcome"
      redirect_to onboarding_path
    end
  end
end
