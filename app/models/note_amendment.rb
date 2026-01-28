class NoteAmendment < ApplicationRecord
  include AccountScoped

  encrypts :content
  encrypts :reason_for_amendment

  belongs_to :clinical_note
  belongs_to :author, class_name: "User"

  validates :content, presence: true
  validates :reason_for_amendment, presence: true
  validates :original_content_hash, presence: true

  before_update :prevent_modification
  before_destroy :prevent_modification

  after_create do
    AuditLog.log(action: "note_amendment.created", resource: self)
  end

  private

  def prevent_modification
    raise ActiveRecord::ReadOnlyRecord, "Note amendments are immutable"
  end
end
