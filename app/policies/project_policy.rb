class ProjectPolicy < ApplicationPolicy
  def show?    = user.admin? || record.owner_id == user.id || record.members.exists?(user.id)
  def update?  = user.admin? || record.owner_id == user.id
  def destroy? = user.admin?
  def board?   = show?
  def burndown? = show?

  class Scope < ApplicationPolicy::Scope
    def resolve
      Project.for_user(user)
    end
  end
end
