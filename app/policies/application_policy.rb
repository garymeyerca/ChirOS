class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    true
  end

  def show?
    true
  end

  def create?
    admin_or_practitioner?
  end

  def new?
    create?
  end

  def update?
    admin_or_practitioner?
  end

  def edit?
    update?
  end

  def destroy?
    admin?
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      scope.all
    end

    private

    attr_reader :user, :scope
  end

  private

  def membership
    @membership ||= user.memberships.find_by(account: Current.account)
  end

  def owner?
    membership&.owner?
  end

  def admin?
    membership&.admin?
  end

  def practitioner?
    membership&.practitioner?
  end

  def staff?
    membership&.staff?
  end

  def billing?
    membership&.billing?
  end

  def admin_or_practitioner?
    admin? || practitioner?
  end

  def can_access_phi?
    admin? || practitioner?
  end
end
