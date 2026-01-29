class ApplicationController < ActionController::Base
  include Authentication
  include Pundit::Authorization

  allow_browser versions: :modern
  stale_when_importmap_changes

  set_current_tenant_through_filter
  before_action :set_current_attributes
  before_action :set_current_account
  before_action :check_session_timeout

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def set_current_attributes
    Current.request_id = request.request_id
    Current.ip_address = request.remote_ip
    Current.user_agent = request.user_agent
  end

  def set_current_account
    return unless Current.user

    Current.account = current_account
    set_current_tenant(Current.account)
  end

  def current_account
    @current_account ||= Current.user&.current_account
  end
  helper_method :current_account

  def current_user
    Current.user
  end
  helper_method :current_user

  def check_session_timeout
    return unless Current.session

    if Current.session.expired?
      Current.session.destroy
      redirect_to new_session_path, alert: "Your session has expired due to inactivity."
    else
      Current.session.touch_activity!
    end
  end

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_back(fallback_location: root_path)
  end
end
