module InvoicesHelper
  def invoice_status_class(status)
    case status.to_s
    when "draft"
      "bg-gray-100 text-gray-800"
    when "open"
      "bg-blue-100 text-blue-800"
    when "paid"
      "bg-green-100 text-green-800"
    when "void"
      "bg-red-100 text-red-800"
    else
      "bg-gray-100 text-gray-800"
    end
  end

  def invoice_status_badge_class(status)
    case status.to_s
    when "draft"
      "badge-neutral"
    when "open"
      "badge-lavender"
    when "paid"
      "badge-sage"
    when "void"
      "badge-terracotta"
    else
      "badge-neutral"
    end
  end
end
