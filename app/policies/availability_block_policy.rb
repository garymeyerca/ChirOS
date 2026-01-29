class AvailabilityBlockPolicy < ApplicationPolicy
  def index?
    admin_or_practitioner?
  end

  def create?
    admin_or_practitioner?
  end

  def update?
    admin? || owns_block?
  end

  def destroy?
    admin? || owns_block?
  end

  def manage_all?
    admin?
  end

  class Scope < Scope
    def resolve
      if admin?
        scope.all
      else
        scope.for_user(user)
      end
    end

    private

    def membership
      @membership ||= user.memberships.find_by(account: Current.account)
    end

    def admin?
      membership&.admin?
    end
  end

  private

  def owns_block?
    record.user_id == user.id
  end
end
