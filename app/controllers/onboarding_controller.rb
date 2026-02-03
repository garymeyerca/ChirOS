class OnboardingController < ApplicationController
  layout "onboarding"

  before_action :redirect_if_completed, except: [:complete]
  before_action :set_progress

  def show
    redirect_to action: current_account.current_onboarding_step
  end

  def welcome
    @step = "welcome"
  end

  def practitioner_profile
    @step = "practitioner_profile"
    @membership = current_membership
  end

  def update_practitioner_profile
    @membership = current_membership

    if @membership.update(practitioner_params)
      mark_step_complete("practitioner_profile")
      redirect_to practice_details_onboarding_path
    else
      @step = "practitioner_profile"
      render :practitioner_profile, status: :unprocessable_entity
    end
  end

  def practice_details
    @step = "practice_details"
    @account = current_account
  end

  def update_practice_details
    @account = current_account

    if @account.update(practice_params)
      mark_step_complete("practice_details")
      redirect_to compliance_profile_onboarding_path
    else
      @step = "practice_details"
      render :practice_details, status: :unprocessable_entity
    end
  end

  def compliance_profile
    @step = "compliance_profile"
    @account = current_account
  end

  def update_compliance_profile
    @account = current_account

    if @account.update(compliance_params)
      mark_step_complete("compliance_profile")
      redirect_to services_review_onboarding_path
    else
      @step = "compliance_profile"
      render :compliance_profile, status: :unprocessable_entity
    end
  end

  def services_review
    @step = "services_review"
    @service_types = current_account.service_types.order(:name)
  end

  def update_services_review
    mark_step_complete("services_review")
    redirect_to first_patient_onboarding_path
  end

  def skip_services_review
    mark_step_complete("services_review")
    redirect_to first_patient_onboarding_path
  end

  def first_patient
    @step = "first_patient"
    @patient = current_account.patients.new
  end

  def create_first_patient
    @patient = current_account.patients.new(patient_params)

    if @patient.save
      mark_step_complete("first_patient")
      AuditLog.log(action: "patient.created", resource: @patient)
      complete_onboarding
      redirect_to complete_onboarding_path
    else
      @step = "first_patient"
      render :first_patient, status: :unprocessable_entity
    end
  end

  def skip_first_patient
    mark_step_complete("first_patient")
    complete_onboarding
    redirect_to complete_onboarding_path
  end

  def complete
    @step = "complete"
  end

  private

  def redirect_if_completed
    redirect_to dashboard_path if current_account.onboarding_completed?
  end

  def set_progress
    @progress = current_account.onboarding_progress_percentage
    @current_step_index = OnboardingStep::STEPS.index(current_account.current_onboarding_step) || 0
    @total_steps = OnboardingStep::STEPS.length
  end

  def current_membership
    @current_membership ||= current_user.memberships.find_by(account: current_account)
  end

  def mark_step_complete(step_key)
    step = current_account.find_or_initialize_onboarding_step(step_key)
    step.complete!
    current_account.advance_onboarding_step!(OnboardingStep.next_step(step_key))
  end

  def complete_onboarding
    current_account.complete_onboarding!
  end

  def practitioner_params
    params.require(:membership).permit(:license_type, :license_number, :license_state, :license_expiry, :npi_number)
  end

  def practice_params
    params.require(:account).permit(:name, :practice_display_name, :timezone, :reply_to_email)
  end

  def compliance_params
    params.require(:account).permit(:jurisdiction, :compliance_profile, :send_appointment_reminders, :send_payment_receipts, :reminder_hours_before)
  end

  def patient_params
    params.require(:patient).permit(:first_name, :last_name, :email, :phone_number)
  end
end
