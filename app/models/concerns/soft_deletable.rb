module SoftDeletable
  extend ActiveSupport::Concern

  RETENTION_YEARS = 7

  included do
    default_scope { where(deleted_at: nil) }

    scope :deleted, -> { unscoped.where.not(deleted_at: nil) }
    scope :with_deleted, -> { unscoped }
  end

  def soft_delete!
    update!(
      deleted_at: Time.current,
      retention_until: RETENTION_YEARS.years.from_now
    )
  end

  def restore!
    update!(deleted_at: nil, retention_until: nil)
  end

  def deleted?
    deleted_at.present?
  end
end
