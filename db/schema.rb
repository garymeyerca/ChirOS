# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_02_03_191832) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "baa_signed_at"
    t.string "compliance_profile"
    t.datetime "created_at", null: false
    t.string "data_residency", default: "us"
    t.string "jurisdiction"
    t.string "name", null: false
    t.datetime "onboarding_completed_at"
    t.string "onboarding_step", default: "welcome"
    t.string "practice_display_name"
    t.integer "reminder_hours_before", default: 24
    t.string "reply_to_email"
    t.integer "self_booking_advance_days", default: 30
    t.boolean "self_booking_enabled", default: false
    t.integer "self_booking_minimum_notice_hours", default: 24
    t.boolean "self_booking_requires_approval", default: true
    t.boolean "send_appointment_reminders", default: true
    t.boolean "send_payment_receipts", default: true
    t.jsonb "settings", default: {}, null: false
    t.string "stripe_account_id"
    t.string "subdomain", null: false
    t.string "timezone", default: "UTC", null: false
    t.datetime "updated_at", null: false
    t.index ["subdomain"], name: "index_accounts_on_subdomain", unique: true
  end

  create_table "appointments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.datetime "approved_at"
    t.uuid "approved_by_id"
    t.uuid "booking_token_id"
    t.string "cancellation_reason"
    t.datetime "created_at", null: false
    t.datetime "ends_at", null: false
    t.text "internal_notes"
    t.uuid "patient_id", null: false
    t.datetime "reminder_sent_at"
    t.string "reminder_token"
    t.boolean "requires_approval", default: false
    t.uuid "service_type_id", null: false
    t.datetime "starts_at", null: false
    t.string "status", default: "scheduled", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["account_id", "status"], name: "index_appointments_on_account_and_status"
    t.index ["account_id", "user_id"], name: "index_appointments_on_account_and_user"
    t.index ["account_id"], name: "index_appointments_on_account_id"
    t.index ["approved_by_id"], name: "index_appointments_on_approved_by_id"
    t.index ["booking_token_id"], name: "index_appointments_on_booking_token_id"
    t.index ["patient_id", "starts_at"], name: "index_appointments_on_patient_id_and_starts_at"
    t.index ["patient_id"], name: "index_appointments_on_patient_id"
    t.index ["reminder_token"], name: "index_appointments_on_reminder_token", unique: true, where: "(reminder_token IS NOT NULL)"
    t.index ["requires_approval"], name: "index_appointments_on_requires_approval", where: "(requires_approval = true)"
    t.index ["service_type_id"], name: "index_appointments_on_service_type_id"
    t.index ["status"], name: "index_appointments_on_status"
    t.index ["user_id", "starts_at"], name: "index_appointments_on_user_id_and_starts_at"
    t.index ["user_id"], name: "index_appointments_on_user_id"
  end

  create_table "audit_logs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id"
    t.string "action", null: false
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.jsonb "metadata", default: {}, null: false
    t.string "request_id"
    t.uuid "resource_id"
    t.string "resource_type", null: false
    t.string "user_agent"
    t.uuid "user_id"
    t.index ["account_id", "action"], name: "index_audit_logs_on_account_and_action"
    t.index ["account_id"], name: "index_audit_logs_on_account_id"
    t.index ["action"], name: "index_audit_logs_on_action"
    t.index ["created_at"], name: "index_audit_logs_on_created_at"
    t.index ["resource_type", "resource_id"], name: "index_audit_logs_on_resource_type_and_resource_id"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "availability_blocks", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.datetime "created_at", null: false
    t.datetime "ends_at", null: false
    t.string "rrule"
    t.uuid "service_type_id"
    t.datetime "starts_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["account_id"], name: "index_availability_blocks_on_account_id"
    t.index ["service_type_id"], name: "index_availability_blocks_on_service_type_id"
    t.index ["user_id", "starts_at", "ends_at"], name: "index_availability_blocks_on_user_id_and_starts_at_and_ends_at"
    t.index ["user_id"], name: "index_availability_blocks_on_user_id"
  end

  create_table "booking_tokens", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.integer "max_uses"
    t.uuid "patient_id", null: false
    t.string "purpose", default: "booking", null: false
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.integer "uses_count", default: 0, null: false
    t.index ["account_id", "purpose"], name: "index_booking_tokens_on_account_id_and_purpose"
    t.index ["account_id"], name: "index_booking_tokens_on_account_id"
    t.index ["active"], name: "index_booking_tokens_on_active"
    t.index ["expires_at"], name: "index_booking_tokens_on_expires_at"
    t.index ["patient_id"], name: "index_booking_tokens_on_patient_id"
    t.index ["token"], name: "index_booking_tokens_on_token", unique: true
  end

  create_table "clinical_notes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.uuid "appointment_id", null: false
    t.uuid "author_id", null: false
    t.text "content"
    t.string "content_hash"
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.string "diagnosis_codes"
    t.datetime "finalized_at"
    t.datetime "retention_until"
    t.text "risk_assessment"
    t.string "status", default: "draft", null: false
    t.text "treatment_plan"
    t.datetime "updated_at", null: false
    t.index ["account_id", "status"], name: "index_clinical_notes_on_account_and_status"
    t.index ["account_id"], name: "index_clinical_notes_on_account_id"
    t.index ["appointment_id"], name: "index_clinical_notes_on_appointment_id"
    t.index ["author_id"], name: "index_clinical_notes_on_author_id"
    t.index ["deleted_at"], name: "index_clinical_notes_on_deleted_at"
    t.index ["finalized_at"], name: "index_clinical_notes_on_finalized_at"
    t.index ["status"], name: "index_clinical_notes_on_status"
  end

  create_table "consents", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.string "consent_type", null: false
    t.datetime "created_at", null: false
    t.string "document_version"
    t.datetime "expires_at"
    t.datetime "granted_at", null: false
    t.string "ip_address"
    t.uuid "patient_id", null: false
    t.datetime "revoked_at"
    t.text "signature_data"
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_consents_on_account_id"
    t.index ["patient_id", "consent_type"], name: "index_consents_on_patient_id_and_consent_type"
    t.index ["patient_id"], name: "index_consents_on_patient_id"
    t.index ["status"], name: "index_consents_on_status"
  end

  create_table "invoices", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.uuid "appointment_id"
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.string "invoice_number", null: false
    t.uuid "patient_id", null: false
    t.datetime "retention_until"
    t.string "status", default: "draft", null: false
    t.string "stripe_invoice_id"
    t.integer "subtotal_cents", default: 0, null: false
    t.integer "tax_cents", default: 0, null: false
    t.integer "total_cents", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "invoice_number"], name: "index_invoices_on_account_id_and_invoice_number", unique: true
    t.index ["account_id"], name: "index_invoices_on_account_id"
    t.index ["appointment_id"], name: "index_invoices_on_appointment_id"
    t.index ["deleted_at"], name: "index_invoices_on_deleted_at"
    t.index ["patient_id", "status"], name: "index_invoices_on_client_and_status"
    t.index ["patient_id"], name: "index_invoices_on_patient_id"
    t.index ["status"], name: "index_invoices_on_status"
  end

  create_table "memberships", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.datetime "created_at", null: false
    t.date "license_expiry"
    t.string "license_number"
    t.string "license_state"
    t.string "license_type"
    t.string "npi_number"
    t.jsonb "permissions", default: {}, null: false
    t.string "role", default: "staff", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["account_id"], name: "index_memberships_on_account_id"
    t.index ["role"], name: "index_memberships_on_role"
    t.index ["user_id", "account_id"], name: "index_memberships_on_user_id_and_account_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "note_amendments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.uuid "author_id", null: false
    t.uuid "clinical_note_id", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.string "original_content_hash", null: false
    t.text "reason_for_amendment", null: false
    t.index ["account_id"], name: "index_note_amendments_on_account_id"
    t.index ["author_id"], name: "index_note_amendments_on_author_id"
    t.index ["clinical_note_id"], name: "index_note_amendments_on_clinical_note_id"
    t.index ["created_at"], name: "index_note_amendments_on_created_at"
  end

  create_table "onboarding_steps", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "status", default: "pending", null: false
    t.string "step_key", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "step_key"], name: "index_onboarding_steps_on_account_id_and_step_key", unique: true
    t.index ["account_id"], name: "index_onboarding_steps_on_account_id"
    t.index ["status"], name: "index_onboarding_steps_on_status"
  end

  create_table "patients", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.text "address"
    t.string "calendar_identifier", null: false
    t.datetime "created_at", null: false
    t.date "date_of_birth"
    t.datetime "deleted_at"
    t.string "email"
    t.string "emergency_contact_name"
    t.string "emergency_contact_phone"
    t.string "emergency_contact_relationship"
    t.string "first_name"
    t.string "jurisdiction"
    t.string "last_name"
    t.string "phone_number"
    t.datetime "retention_until"
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "calendar_identifier"], name: "index_patients_on_account_id_and_calendar_identifier", unique: true
    t.index ["account_id", "email"], name: "index_patients_on_account_id_and_email"
    t.index ["account_id"], name: "index_patients_on_account_id"
    t.index ["deleted_at"], name: "index_patients_on_deleted_at"
    t.index ["status"], name: "index_patients_on_status"
  end

  create_table "payments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.integer "amount_cents", null: false
    t.datetime "created_at", null: false
    t.uuid "invoice_id", null: false
    t.string "last_four"
    t.uuid "patient_id", null: false
    t.string "receipt_number"
    t.datetime "receipt_sent_at"
    t.string "status", default: "pending", null: false
    t.string "stripe_charge_id"
    t.string "stripe_payment_intent_id"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_payments_on_account_id"
    t.index ["invoice_id", "status"], name: "index_payments_on_invoice_and_status"
    t.index ["invoice_id"], name: "index_payments_on_invoice_id"
    t.index ["patient_id"], name: "index_payments_on_patient_id"
    t.index ["receipt_number"], name: "index_payments_on_receipt_number", unique: true, where: "(receipt_number IS NOT NULL)"
    t.index ["status"], name: "index_payments_on_status"
  end

  create_table "service_types", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.boolean "available_for_self_booking", default: false, null: false
    t.integer "buffer_after_minutes", default: 10
    t.integer "buffer_before_minutes", default: 0
    t.string "category", default: "standard", null: false
    t.datetime "created_at", null: false
    t.integer "default_rate_cents", null: false
    t.integer "duration_minutes", default: 50, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "name"], name: "index_service_types_on_account_id_and_name", unique: true
    t.index ["account_id"], name: "index_service_types_on_account_id"
    t.index ["category"], name: "index_service_types_on_category"
  end

  create_table "sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "last_active_at"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.uuid "user_id", null: false
    t.index ["user_id", "last_active_at"], name: "index_sessions_on_user_and_last_active"
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "stripe_customers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.datetime "created_at", null: false
    t.string "default_payment_method_id"
    t.uuid "patient_id", null: false
    t.string "stripe_customer_id"
    t.datetime "updated_at", null: false
    t.index ["account_id", "patient_id"], name: "index_stripe_customers_on_account_id_and_patient_id", unique: true
    t.index ["account_id"], name: "index_stripe_customers_on_account_id"
    t.index ["patient_id"], name: "index_stripe_customers_on_patient_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.integer "failed_login_attempts", default: 0, null: false
    t.datetime "last_activity_at"
    t.datetime "locked_at"
    t.datetime "password_changed_at"
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  create_table "webhook_events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id"
    t.datetime "created_at", null: false
    t.string "event_type", null: false
    t.datetime "processed_at"
    t.string "stripe_event_id", null: false
    t.index ["account_id"], name: "index_webhook_events_on_account_id"
    t.index ["event_type"], name: "index_webhook_events_on_event_type"
    t.index ["stripe_event_id"], name: "index_webhook_events_on_stripe_event_id", unique: true
  end

  add_foreign_key "appointments", "accounts"
  add_foreign_key "appointments", "booking_tokens"
  add_foreign_key "appointments", "patients"
  add_foreign_key "appointments", "service_types"
  add_foreign_key "appointments", "users"
  add_foreign_key "appointments", "users", column: "approved_by_id"
  add_foreign_key "audit_logs", "accounts"
  add_foreign_key "audit_logs", "users"
  add_foreign_key "availability_blocks", "accounts"
  add_foreign_key "availability_blocks", "service_types"
  add_foreign_key "availability_blocks", "users"
  add_foreign_key "booking_tokens", "accounts"
  add_foreign_key "booking_tokens", "patients"
  add_foreign_key "clinical_notes", "accounts"
  add_foreign_key "clinical_notes", "appointments"
  add_foreign_key "clinical_notes", "users", column: "author_id"
  add_foreign_key "consents", "accounts"
  add_foreign_key "consents", "patients"
  add_foreign_key "invoices", "accounts"
  add_foreign_key "invoices", "appointments"
  add_foreign_key "invoices", "patients"
  add_foreign_key "memberships", "accounts"
  add_foreign_key "memberships", "users"
  add_foreign_key "note_amendments", "accounts"
  add_foreign_key "note_amendments", "clinical_notes"
  add_foreign_key "note_amendments", "users", column: "author_id"
  add_foreign_key "onboarding_steps", "accounts"
  add_foreign_key "patients", "accounts"
  add_foreign_key "payments", "accounts"
  add_foreign_key "payments", "invoices"
  add_foreign_key "payments", "patients"
  add_foreign_key "service_types", "accounts"
  add_foreign_key "sessions", "users"
  add_foreign_key "stripe_customers", "accounts"
  add_foreign_key "stripe_customers", "patients"
  add_foreign_key "webhook_events", "accounts"
end
