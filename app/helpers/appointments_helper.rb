module AppointmentsHelper
  def appointment_status_class(status)
    case status.to_s
    when "scheduled"
      "bg-blue-100 text-blue-800"
    when "confirmed"
      "bg-green-100 text-green-800"
    when "in_progress"
      "bg-yellow-100 text-yellow-800"
    when "completed"
      "bg-gray-100 text-gray-800"
    when "cancelled"
      "bg-red-100 text-red-800"
    when "no_show"
      "bg-orange-100 text-orange-800"
    else
      "bg-gray-100 text-gray-800"
    end
  end

  def status_badge_class(status)
    case status.to_s
    when "scheduled"
      "badge-lavender"
    when "confirmed"
      "badge-sage"
    when "in_progress"
      "badge-terracotta"
    when "completed"
      "badge-neutral"
    when "cancelled", "no_show"
      "badge-terracotta"
    else
      "badge-neutral"
    end
  end
end
