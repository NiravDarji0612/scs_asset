class LeaveRequest < ApplicationRecord
  has_paper_trail

  enum :status, { pending: 0, approved: 1, rejected: 2, cancelled: 3 }, prefix: true

  belongs_to :user
  belongs_to :leave_type
  belongs_to :reviewer, class_name: "User", optional: true

  validates :start_date, :end_date, :days, presence: true
  validate  :end_after_start
  validate  :sufficient_balance, on: :create

  before_validation :calculate_days, on: :create
  after_update_commit :adjust_balance, if: -> { saved_change_to_status? }

  scope :for_year, ->(year) { where("EXTRACT(year FROM start_date) = ?", year) }

  def duration_label
    "#{start_date} → #{end_date} (#{days}d)"
  end

  private

  def end_after_start
    return if end_date.blank? || start_date.blank?

    errors.add(:end_date, "must be after start date") if end_date < start_date
  end

  def calculate_days
    return if start_date.blank? || end_date.blank?

    self.days = (start_date..end_date).count { |d| (1..5).cover?(d.wday) }
  end

  def sufficient_balance
    bal = LeaveBalance.for(user, leave_type, start_date&.year || Date.current.year)
    errors.add(:base, "Insufficient leave balance") if bal.balance_days < days.to_d
  end

  def adjust_balance
    return unless status_approved?

    bal = LeaveBalance.for(user, leave_type, start_date.year)
    bal.update!(balance_days: bal.balance_days - days)
  end
end
