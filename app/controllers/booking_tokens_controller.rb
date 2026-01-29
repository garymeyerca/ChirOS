class BookingTokensController < ApplicationController
  before_action :set_client

  def create
    @booking_token = @client.create_booking_token!(
      expires_in: params[:expires_in]&.to_i&.days || 30.days,
      max_uses: params[:max_uses]&.to_i
    )

    AuditLog.log(action: "booking_token.created", resource: @booking_token)

    respond_to do |format|
      format.html { redirect_to @client, notice: "Booking link created." }
      format.json { render json: { url: @booking_token.booking_url(host: request.base_url) } }
    end
  end

  def destroy
    @booking_token = @client.booking_tokens.find(params[:id])
    @booking_token.deactivate!

    redirect_to @client, notice: "Booking link deactivated."
  end

  private

  def set_client
    @client = current_account.clients.find(params[:client_id])
    authorize @client, :update?
  end
end
