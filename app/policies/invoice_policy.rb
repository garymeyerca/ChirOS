class InvoicePolicy < ApplicationPolicy
  def index?
    admin? || billing?
  end

  def show?
    admin? || billing?
  end

  def create?
    admin? || billing?
  end

  def update?
    (admin? || billing?) && record.draft?
  end

  def destroy?
    admin? && record.draft?
  end

  def finalize_invoice?
    admin? || billing?
  end

  def void_invoice?
    admin?
  end
end
