class WorkSession < ApplicationRecord
  belongs_to :task
  belongs_to :user

  validates :started_at, presence: true
  validate  :end_after_start

  before_save :calculate_duration
  after_save  :update_task_actuals
  after_destroy :update_task_actuals

  scope :for_range, ->(range) { where(started_at: range) }

  private

  def end_after_start
    return if ended_at.blank? || started_at.blank?

    errors.add(:ended_at, "must be after start") if ended_at <= started_at
  end

  def calculate_duration
    self.duration_minutes = ended_at ? ((ended_at - started_at) / 60).to_i : 0
  end

  def update_task_actuals
    task&.recalculate_actual_hours!
  end
end
