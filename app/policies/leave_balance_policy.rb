class LeaveBalancePolicy < ApplicationPolicy
  def index?  = true
  def update? = user.admin?
end
