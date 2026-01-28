class AppointmentPolicy < ApplicationPolicy
  def confirm?
    admin_or_practitioner?
  end

  def start?
    admin_or_practitioner?
  end

  def complete?
    admin_or_practitioner?
  end

  def cancel?
    admin_or_practitioner?
  end
end
