class AppointmentReminderDispatcherJob < ApplicationJob
  queue_as :default

  def perform
    Account.where(send_appointment_reminders: true).find_each do |account|
      dispatch_reminders_for_account(account)
    end
  end

  private

  def dispatch_reminders_for_account(account)
    hours_before = account.reminder_hours_before

    appointments_needing_reminders = account.appointments
      .needs_reminder(hours_before)
      .includes(:client, :service_type)

    appointments_needing_reminders.find_each do |appointment|
      next unless appointment.client.has_email?

      AppointmentReminderJob.perform_later(appointment.id)
    end
  rescue => e
    Rails.logger.error("Reminder dispatch error for account #{account.id}: #{e.message}")
  end
end
