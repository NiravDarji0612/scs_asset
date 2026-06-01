class NotificationPolicy < ApplicationPolicy
  def show?    = record.user_id == user.id
  def destroy? = show?
  def mark_read? = show?

  class Scope < ApplicationPolicy::Scope
    def resolve = scope.where(user_id: user.id)
  end
end
