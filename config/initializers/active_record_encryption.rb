# frozen_string_literal: true

# Active Record Encryption configuration for PHI protection
# Keys should be stored in credentials.yml.enc for production

Rails.application.configure do
  config.active_record.encryption.primary_key = Rails.application.credentials.dig(:active_record_encryption, :primary_key) || "test_primary_key_32_characters!!"
  config.active_record.encryption.deterministic_key = Rails.application.credentials.dig(:active_record_encryption, :deterministic_key) || "test_deterministic_key_32_chars!"
  config.active_record.encryption.key_derivation_salt = Rails.application.credentials.dig(:active_record_encryption, :key_derivation_salt) || "test_key_derivation_salt_value!"
end
