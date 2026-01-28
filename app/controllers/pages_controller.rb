class PagesController < ApplicationController
  allow_unauthenticated_access only: [:home]
  skip_before_action :set_current_account, only: [:home]
  skip_before_action :check_session_timeout, only: [:home]

  layout "marketing", only: [:home]

  def home
    redirect_to dashboard_path if Current.user
  end
end
