class PatientPolicy < ApplicationPolicy
  def show?
    can_access_phi?
  end

  def create?
    admin_or_practitioner?
  end

  def update?
    admin_or_practitioner?
  end

  def destroy?
    admin?
  end
end
