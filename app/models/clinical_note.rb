class ClinicalNote < ApplicationRecord
  include AccountScoped
  include SoftDeletable
  include AASM

  class ImmutabilityError < StandardError; end

  encrypts :content
  encrypts :diagnosis_codes
  encrypts :treatment_plan
  encrypts :risk_assessment

  belongs_to :appointment
  belongs_to :author, class_name: "User"
  has_many :amendments, class_name: "NoteAmendment", dependent: :destroy

  validates :content, presence: true, if: :finalized?

  before_update :prevent_finalized_modification
  before_save :compute_content_hash, if: :content_changed?

  aasm column: :status do
    state :draft, initial: true
    state :finalized

    event :finalize do
      transitions from: :draft, to: :finalized
      before do
        self.finalized_at = Time.current
        compute_content_hash
      end
      after do
        AuditLog.log(action: "clinical_note.finalized", resource: self)
      end
    end
  end

  def add_amendment(content:, reason:, author:)
    amendments.create!(
      account: account,
      author: author,
      content: content,
      reason_for_amendment: reason,
      original_content_hash: content_hash
    )
  end

  private

  def prevent_finalized_modification
    if finalized? && (content_changed? || diagnosis_codes_changed? || treatment_plan_changed? || risk_assessment_changed?)
      raise ImmutabilityError, "Finalized notes cannot be modified. Use amendments instead."
    end
  end

  def compute_content_hash
    combined = [content, diagnosis_codes, treatment_plan, risk_assessment].compact.join("|")
    self.content_hash = Digest::SHA256.hexdigest(combined)
  end
end
