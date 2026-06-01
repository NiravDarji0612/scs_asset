class TaskPolicy < ApplicationPolicy
  def show?    = ProjectPolicy.new(user, record.project).show?
  def create?  = ProjectPolicy.new(user, record.project).show?
  def update?  = show?
  def move?    = update?
  def destroy? = user.admin? || record.project.owner_id == user.id

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.joins(:project).merge(Project.for_user(user))
    end
  end
end
