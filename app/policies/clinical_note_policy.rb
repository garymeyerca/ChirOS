class ClinicalNotePolicy < ApplicationPolicy
  def show?
    can_access_phi?
  end

  def create?
    practitioner?
  end

  def update?
    practitioner? && !record.finalized?
  end

  def finalize?
    practitioner? && record.draft?
  end
end
