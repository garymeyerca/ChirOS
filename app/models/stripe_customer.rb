class StripeCustomer < ApplicationRecord
  include AccountScoped

  encrypts :stripe_customer_id
  encrypts :default_payment_method_id

  belongs_to :client

  validates :client_id, uniqueness: { scope: :account_id }
end
