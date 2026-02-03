module Public
  class PaymentsController < BaseController
    before_action :set_invoice
    before_action :check_invoice_payable, only: [:show, :create]

    def show
      @amount = @invoice.total
    end

    def create
      result = PaymentIntentCreator.new(
        invoice: @invoice,
        booking_token: @booking_token
      ).call

      if result.success?
        @payment = result.payment
        @client_secret = result.client_secret

        render json: {
          client_secret: @client_secret,
          payment_id: @payment.id
        }
      else
        render json: { error: result.error }, status: :unprocessable_entity
      end
    end

    def success
      @payment = current_account.payments.find_by(id: params[:payment_id])
      redirect_to public_payment_path(token: @token, invoice_id: @invoice.id) unless @payment
    end

    private

    def set_invoice
      @invoice = current_account.invoices
        .where(patient: current_patient)
        .find_by(id: params[:invoice_id])

      render "public/invoice_not_found", status: :not_found unless @invoice
    end

    def check_invoice_payable
      return if @invoice.open?

      if @invoice.paid?
        redirect_to public_payment_success_path(
          token: @token,
          invoice_id: @invoice.id
        ), notice: "This invoice has already been paid."
      else
        render "public/invoice_not_found", status: :not_found
      end
    end
  end
end
