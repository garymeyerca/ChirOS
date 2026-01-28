class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Try again later." }

  def new
  end

  def create
    user = User.find_by(email_address: params[:email_address])

    if user&.locked?
      redirect_to new_session_path, alert: "Account is locked. Please try again later."
      return
    end

    if user&.authenticate(params[:password])
      user.record_successful_login!
      start_new_session_for user
      Current.session.update!(last_active_at: Time.current)
      AuditLog.log(action: "user.login", resource: user)
      redirect_to after_authentication_url
    else
      user&.record_failed_login!
      redirect_to new_session_path, alert: "Try another email address or password."
    end
  end

  def destroy
    AuditLog.log(action: "user.logout", resource: Current.user) if Current.user
    terminate_session
    redirect_to new_session_path, status: :see_other
  end
end
