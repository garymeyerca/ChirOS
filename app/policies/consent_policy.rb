class ConsentPolicy < ApplicationPolicy
  def index?
    can_access_phi?
  end

  def create?
    admin_or_practitioner?
  end
end
