# frozen_string_literal: true

# Active Record Encryption configuration for PHI protection
# Keys MUST be stored in credentials.yml.enc for production

Rails.application.configure do
  primary_key = Rails.application.credentials.dig(:active_record_encryption, :primary_key)
  deterministic_key = Rails.application.credentials.dig(:active_record_encryption, :deterministic_key)
  key_derivation_salt = Rails.application.credentials.dig(:active_record_encryption, :key_derivation_salt)

  if Rails.env.production?
    unless primary_key && deterministic_key && key_derivation_salt
      raise "Active Record Encryption keys are required in production. " \
            "Run `rails credentials:edit` and add active_record_encryption keys."
    end
  end

  # In development/test, use test keys only if credentials are not set
  config.active_record.encryption.primary_key = primary_key || "test_primary_key_32_characters!!"
  config.active_record.encryption.deterministic_key = deterministic_key || "test_deterministic_key_32_chars!"
  config.active_record.encryption.key_derivation_salt = key_derivation_salt || "test_key_derivation_salt_value!"

  # In test environment, support reading unencrypted fixture data
  if Rails.env.test?
    config.active_record.encryption.support_unencrypted_data = true
  end
end
