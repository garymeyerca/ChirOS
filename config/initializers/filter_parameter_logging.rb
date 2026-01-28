# Be sure to restart your server when you modify this file.

# Configure parameters to be partially matched (e.g. passw matches password) and filtered from the log file.
# Use this to limit dissemination of sensitive information.
# See the ActiveSupport::ParameterFilter documentation for supported notations and behaviors.

# HIPAA/PIPEDA Compliance: Filter all PHI from logs
Rails.application.config.filter_parameters += [
  # Standard sensitive fields
  :passw, :secret, :token, :_key, :crypt, :salt, :certificate, :otp, :cvv, :cvc,

  # PHI fields
  :email, :email_address,
  :phone, :phone_number,
  :address,
  :birth, :dob, :date_of_birth,
  :ssn, :social_security,

  # Client/Patient data
  :first_name, :last_name, :name, :full_name,
  :emergency_contact,

  # Clinical data
  :diagnosis, :diagnosis_codes,
  :notes, :content, :internal_notes,
  :treatment, :treatment_plan,
  :risk, :risk_assessment,
  :signature, :signature_data,

  # Payment data
  :stripe, :card, :account_number, :routing_number
]
