class LeaveRequestPolicy < ApplicationPolicy
  def show?    = user.admin? || user.manager? || record.user_id == user.id
  def create?  = true
  def update?  = user.admin? || (record.user_id == user.id && record.status_pending?)
  def approve? = user.manager_or_admin?
  def reject?  = approve?
  def destroy? = user.admin? || (record.user_id == user.id && record.status_pending?)

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.all if user.manager_or_admin?

      scope.where(user_id: user.id)
    end
  end
end
