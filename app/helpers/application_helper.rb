module ApplicationHelper
  STATUS_BADGE_CLASSES = {
    # Appointment statuses
    "scheduled" => "badge-lavender",
    "pending_approval" => "badge-terracotta",
    "confirmed" => "badge-sage",
    "in_progress" => "badge-terracotta",
    "completed" => "badge-neutral",
    "cancelled" => "badge-terracotta",
    "no_show" => "badge-terracotta",
    "rejected" => "badge-terracotta",
    # Invoice statuses
    "draft" => "badge-neutral",
    "open" => "badge-lavender",
    "paid" => "badge-sage",
    "void" => "badge-terracotta",
    # Payment statuses
    "pending" => "badge-neutral",
    "processing" => "badge-lavender",
    "succeeded" => "badge-sage",
    "failed" => "badge-terracotta",
    "refunded" => "badge-terracotta",
    # Client statuses
    "active" => "badge-sage",
    "inactive" => "badge-neutral",
    "discharged" => "badge-terracotta"
  }.freeze

  def status_badge_class(status)
    STATUS_BADGE_CLASSES[status.to_s] || "badge-neutral"
  end
end
