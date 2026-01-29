class AppointmentReminderJob < ApplicationJob
  queue_as :default

  # Retry once if there's a transient error
  retry_on StandardError, wait: 5.minutes, attempts: 2

  # Don't retry if the record is gone
  discard_on ActiveRecord::RecordNotFound

  def perform(appointment_id)
    appointment = Appointment.find(appointment_id)

    # Idempotency: skip if already sent
    return if appointment.reminder_sent_at.present?

    # Skip if appointment is no longer active
    return unless [:scheduled, :confirmed].include?(appointment.status.to_sym)

    # Skip if client has no email
    return unless appointment.client.has_email?

    # Skip if account has disabled reminders
    return unless appointment.account.send_appointment_reminders?

    ActiveRecord::Base.transaction do
      AppointmentMailer.reminder(appointment).deliver_now
      appointment.mark_reminder_sent!

      AuditLog.log(
        action: "appointment.reminder_sent",
        resource: appointment,
        metadata: { recipient: appointment.client.calendar_identifier }
      )
    end
  rescue => e
    Rails.logger.error("Failed to send reminder for appointment #{appointment_id}: #{e.message}")
    raise # Re-raise to trigger retry
  end
end
