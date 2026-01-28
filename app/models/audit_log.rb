class AuditLog < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :account, optional: true

  validates :action, presence: true
  validates :resource_type, presence: true

  before_update :prevent_modification
  before_destroy :prevent_modification

  scope :for_resource, ->(resource) { where(resource_type: resource.class.name, resource_id: resource.id) }
  scope :by_user, ->(user) { where(user: user) }
  scope :recent, -> { order(created_at: :desc) }

  class << self
    def log(action:, resource:, metadata: {})
      create!(
        user: Current.user,
        account: Current.account,
        action: action,
        resource_type: resource.class.name,
        resource_id: resource.id,
        ip_address: Current.ip_address,
        user_agent: Current.user_agent,
        request_id: Current.request_id,
        metadata: sanitize_metadata(metadata)
      )
    end

    private

    def sanitize_metadata(metadata)
      metadata.transform_keys(&:to_s).slice(*allowed_metadata_keys)
    end

    def allowed_metadata_keys
      %w[field_names status_change old_status new_status]
    end
  end

  private

  def prevent_modification
    raise ActiveRecord::ReadOnlyRecord, "Audit logs are immutable"
  end
end
