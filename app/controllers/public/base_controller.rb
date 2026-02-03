module Public
  class BaseController < ActionController::Base
    layout "public"

    protect_from_forgery with: :exception

    before_action :set_token
    before_action :validate_token
    before_action :set_current_account

    helper_method :current_account, :current_patient

    private

    def set_token
      @token = params[:token]
      @booking_token = BookingToken.find_by(token: @token)
    end

    def validate_token
      return render_invalid_token unless @booking_token
      return render_token_expired if @booking_token.expired?
      return render_token_invalid unless @booking_token.active?
    end

    def set_current_account
      @account = @booking_token&.account
      ActsAsTenant.current_tenant = @account
    end

    def current_account
      @account
    end

    def current_patient
      @booking_token&.patient
    end

    def render_invalid_token
      render "public/invalid_token", status: :not_found
    end

    def render_token_expired
      render "public/invalid_token", status: :gone
    end

    def render_token_invalid
      render "public/invalid_token", status: :forbidden
    end

    def render_booking_disabled
      render "public/booking_disabled", status: :forbidden
    end
  end
end
