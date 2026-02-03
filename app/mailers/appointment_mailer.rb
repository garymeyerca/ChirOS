class AppointmentMailer < ApplicationMailer
  def reminder(appointment)
    @appointment = appointment
    @account = appointment.account
    @patient = appointment.patient

    # PHI Protection: Use calendar identifier, not client name
    @calendar_identifier = @patient.calendar_identifier
    @appointment_date = appointment.starts_at.in_time_zone(@account.timezone).strftime("%A, %B %d, %Y")
    @appointment_time = appointment.starts_at.in_time_zone(@account.timezone).strftime("%l:%M %p").strip
    @duration = appointment.duration_minutes
    @practice_name = @account.display_name_for_emails

    mail(
      to: @patient.email,
      from: from_address,
      reply_to: reply_to_address,
      subject: appointment_reminder_subject
    )
  end

  def pending_approval_notification(appointment)
    @appointment = appointment
    @account = appointment.account
    @patient = appointment.patient
    @practitioner = appointment.user

    @calendar_identifier = @patient.calendar_identifier
    @appointment_date = appointment.starts_at.in_time_zone(@account.timezone).strftime("%A, %B %d, %Y")
    @appointment_time = appointment.starts_at.in_time_zone(@account.timezone).strftime("%l:%M %p").strip
    @practice_name = @account.display_name_for_emails

    mail(
      to: @practitioner.email_address,
      from: from_address,
      subject: "New appointment request pending approval"
    )
  end

  def booking_confirmed(appointment)
    @appointment = appointment
    @account = appointment.account
    @patient = appointment.patient

    @calendar_identifier = @patient.calendar_identifier
    @appointment_date = appointment.starts_at.in_time_zone(@account.timezone).strftime("%A, %B %d, %Y")
    @appointment_time = appointment.starts_at.in_time_zone(@account.timezone).strftime("%l:%M %p").strip
    @duration = appointment.duration_minutes
    @practice_name = @account.display_name_for_emails

    mail(
      to: @patient.email,
      from: from_address,
      reply_to: reply_to_address,
      subject: booking_confirmed_subject
    )
  end

  private

  def from_address
    "noreply@chiros.app"
  end

  def reply_to_address
    @account.reply_to_email.presence || from_address
  end

  # PHI Protection: Subject lines must NOT contain client names or service types
  # Service types could reveal treatment (e.g., "Couples Therapy", "Addiction Counseling")
  def appointment_reminder_subject
    "Appointment Reminder"
  end

  def booking_confirmed_subject
    "Your appointment has been confirmed"
  end
end
