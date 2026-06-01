class LeaveBalance < ApplicationRecord
  belongs_to :user
  belongs_to :leave_type

  validates :year, presence: true, uniqueness: { scope: %i[user_id leave_type_id] }
  validates :balance_days, numericality: { greater_than_or_equal_to: 0 }

  def self.for(user, leave_type, year = Date.current.year)
    find_or_create_by!(user:, leave_type:, year:) do |b|
      b.balance_days = leave_type.default_balance_days
    end
  end
end
