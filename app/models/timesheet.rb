class Timesheet < ApplicationRecord
  has_paper_trail

  enum :status, { draft: 0, submitted: 1, approved: 2, rejected: 3 }, prefix: true

  belongs_to :user
  belongs_to :project, optional: true
  belongs_to :task, optional: true
  belongs_to :approver, class_name: "User", optional: true

  validates :work_date, :hours, presence: true
  validates :hours, numericality: { greater_than: 0, less_than_or_equal_to: 24 }

  scope :for_week, ->(date) { where(work_date: date.beginning_of_week..date.end_of_week) }
end
