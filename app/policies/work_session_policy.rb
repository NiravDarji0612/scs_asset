class WorkSessionPolicy < ApplicationPolicy
  def index?   = TaskPolicy.new(user, record.task).show?
  def create?  = index?
  def update?  = user.admin? || record.user_id == user.id
  def destroy? = update?
end
