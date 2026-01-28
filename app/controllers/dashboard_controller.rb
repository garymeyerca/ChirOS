class DashboardController < ApplicationController
  def show
    @today_appointments = current_account.appointments
                            .includes(:client, :service_type)
                            .today
                            .order(:starts_at)
    @upcoming_appointments = current_account.appointments
                              .includes(:client, :service_type)
                              .upcoming
                              .limit(5)
  end
end
