class RegistrationsController < ApplicationController
  allow_unauthenticated_access only: [ :new, :create ]
  skip_before_action :set_current_account, only: [ :new, :create ]
  skip_before_action :check_session_timeout, only: [ :new, :create ]

  layout "marketing", only: [ :new ]

  def new
    redirect_to dashboard_path if Current.user
    @user = User.new
  end

  def create
    ActiveRecord::Base.transaction do
      @user = User.new(user_params)

      if @user.save
        # Create their practice account
        account = Account.create!(
          name: account_name,
          subdomain: generate_subdomain,
          timezone: "America/New_York"
        )

        # Make them the owner
        Membership.create!(
          user: @user,
          account: account,
          role: :owner
        )

        # Create default service types
        create_default_service_types(account)

        # Log them in
        start_new_session_for(@user)

        # Redirect to onboarding
        redirect_to onboarding_path, notice: "Welcome to TherapyOS! Let's set up your practice."
      else
        render :new, status: :unprocessable_entity
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    @user.errors.add(:base, "Could not create account: #{e.message}")
    render :new, status: :unprocessable_entity
  end

  private

  def user_params
    params.require(:user).permit(:email_address, :password, :password_confirmation)
  end

  def account_name
    params.dig(:user, :practice_name).presence || "My Practice"
  end

  def generate_subdomain
    base = account_name.parameterize
    base = "practice" if base.blank?

    subdomain = base
    counter = 1

    while Account.exists?(subdomain: subdomain)
      subdomain = "#{base}-#{counter}"
      counter += 1
    end

    subdomain
  end

  def create_default_service_types(account)
    ActsAsTenant.with_tenant(account) do
      [
        { name: "Initial Consultation", category: "intake", duration_minutes: 60, default_rate_cents: 20000 },
        { name: "Individual Therapy", category: "standard", duration_minutes: 50, default_rate_cents: 15000 },
        { name: "Extended Session", category: "extended", duration_minutes: 80, default_rate_cents: 22500 }
      ].each do |attrs|
        ServiceType.create!(attrs)
      end
    end
  end
end
