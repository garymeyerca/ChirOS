class NoteAmendmentPolicy < ApplicationPolicy
  def create?
    practitioner?
  end
end
