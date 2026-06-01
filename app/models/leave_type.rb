class LeaveType < ApplicationRecord
  has_many :leave_requests, dependent: :restrict_with_error
  has_many :leave_balances, dependent: :destroy

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :default_balance_days, numericality: { greater_than_or_equal_to: 0 }
end
