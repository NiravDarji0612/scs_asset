class TimesheetPolicy < ApplicationPolicy
  def show?    = user.admin? || user.manager? || record.user_id == user.id
  def create?  = true
  def update?  = user.admin? || (record.user_id == user.id && !record.status_approved?)
  def approve? = user.manager_or_admin?
  def reject?  = approve?
  def destroy? = update?

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.all if user.manager_or_admin?

      scope.where(user_id: user.id)
    end
  end
end
