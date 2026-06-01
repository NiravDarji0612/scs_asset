class AttendancePolicy < ApplicationPolicy
  def show?    = user.admin? || user.manager? || record.user_id == user.id
  def create?  = true
  def update?  = user.admin? || user.manager?
  def destroy? = user.admin?

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.all if user.admin? || user.manager?

      scope.where(user_id: user.id)
    end
  end
end
