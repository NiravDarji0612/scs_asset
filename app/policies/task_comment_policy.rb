class TaskCommentPolicy < ApplicationPolicy
  def create?  = TaskPolicy.new(user, record.task).show?
  def destroy? = user.admin? || record.user_id == user.id
end
