module Webhooks
  class StripeController < ApplicationController
    skip_before_action :verify_authenticity_token
    skip_before_action :set_current_account
    skip_before_action :check_session_timeout
    allow_unauthenticated_access

    def create
      payload = request.body.read
      sig_header = request.env["HTTP_STRIPE_SIGNATURE"]

      begin
        event = Stripe::Webhook.construct_event(
          payload,
          sig_header,
          stripe_webhook_secret
        )
      rescue JSON::ParserError
        render json: { error: "Invalid payload" }, status: :bad_request
        return
      rescue Stripe::SignatureVerificationError
        render json: { error: "Invalid signature" }, status: :bad_request
        return
      end

      result = StripeWebhookHandler.new(event).process

      case result[:status]
      when :processed, :duplicate, :ignored
        render json: { received: true, status: result[:status] }
      when :error
        render json: { error: result[:message] }, status: :unprocessable_entity
      end
    end

    private

    def stripe_webhook_secret
      Rails.application.credentials.dig(:stripe, :webhook_secret)
    end
  end
end
