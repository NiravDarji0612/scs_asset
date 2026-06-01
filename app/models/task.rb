class Task < ApplicationRecord
  has_paper_trail

  STATUSES = { backlog: 0, todo: 1, in_progress: 2, review: 3, done: 4 }.freeze
  PRIORITIES = { low: 0, medium: 1, high: 2, urgent: 3 }.freeze

  enum :status, STATUSES, prefix: true
  enum :priority, PRIORITIES, prefix: true

  belongs_to :project
  belongs_to :assignee, class_name: "User", optional: true
  belongs_to :reporter, class_name: "User", optional: true

  has_many :task_comments, dependent: :destroy
  has_many :work_sessions, dependent: :destroy
  has_many :timesheets, dependent: :nullify
  has_many_attached :attachments

  validates :title, presence: true

  scope :by_status, ->(s) { where(status: s) }
  scope :recent,    -> { order(created_at: :desc) }
  scope :overdue,   -> { where("due_date < ? AND status <> ?", Date.current, statuses[:done]) }

  def overdue?
    due_date.present? && due_date < Date.current && !status_done?
  end

  def recalculate_actual_hours!
    total = work_sessions.sum(:duration_minutes) / 60.0
    update_column(:actual_hours, total.round(2))
  end

  def self.ransackable_attributes(_ = nil)
    %w[title status priority due_date project_id assignee_id created_at]
  end

  def self.ransackable_associations(_ = nil)
    %w[project assignee reporter task_comments]
  end
end
