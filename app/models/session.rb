class Session < ApplicationRecord
  INACTIVITY_TIMEOUT = 15.minutes

  belongs_to :user

  def expired?
    last_active_at.present? && last_active_at < INACTIVITY_TIMEOUT.ago
  end

  def touch_activity!
    update!(last_active_at: Time.current)
  end
end
