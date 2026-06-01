class UserPolicy < ApplicationPolicy
  def show?
    user.admin? || user.manager? || user == record
  end

  def update?
    user.admin? || user == record
  end

  def destroy?  = user.admin?
  def deactivate? = user.admin?
  def activate?   = user.admin?

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.all if user.admin?
      return scope.all if user.manager?

      scope.where(id: user.id)
    end
  end
end
