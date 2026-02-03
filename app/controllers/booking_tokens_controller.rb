class BookingTokensController < ApplicationController
  before_action :set_patient

  def create
    @booking_token = @patient.create_booking_token!(
      expires_in: params[:expires_in]&.to_i&.days || 30.days,
      max_uses: params[:max_uses]&.to_i
    )

    AuditLog.log(action: "booking_token.created", resource: @booking_token)

    respond_to do |format|
      format.html { redirect_to @patient, notice: "Booking link created." }
      format.json { render json: { url: @booking_token.booking_url(host: request.base_url) } }
    end
  end

  def destroy
    @booking_token = @patient.booking_tokens.find(params[:id])
    @booking_token.deactivate!

    redirect_to @patient, notice: "Booking link deactivated."
  end

  private

  def set_patient
    @patient = current_account.patients.find(params[:patient_id])
    authorize @patient, :update?
  end
end
