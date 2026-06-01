class Attendance < ApplicationRecord
  has_paper_trail

  enum :status, { present: 0, late: 1, half_day: 2, absent: 3, on_leave: 4 }, prefix: true

  belongs_to :user
  belongs_to :overridden_by, class_name: "User", optional: true

  validates :work_date, presence: true, uniqueness: { scope: :user_id }

  before_save :compute_minutes_and_status

  WORK_DAY_MINUTES = 8 * 60
  STANDARD_START   = "09:30"

  scope :for_month, ->(date) { where(work_date: date.beginning_of_month..date.end_of_month) }

  def working?
    checked_in_at.present? && checked_out_at.blank?
  end

  def duration_hours
    (work_minutes / 60.0).round(2)
  end

  def self.ransackable_attributes(_ = nil)
    %w[work_date status user_id checked_in_at checked_out_at work_minutes created_at]
  end

  def self.ransackable_associations(_ = nil)
    %w[user overridden_by]
  end

  private

  def compute_minutes_and_status
    if checked_in_at && checked_out_at
      self.work_minutes = ((checked_out_at - checked_in_at) / 60).to_i
    end

    return if status_on_leave? || status_absent?

    if checked_in_at.present?
      cutoff = Time.zone.parse("#{work_date} #{STANDARD_START}")
      self.status = checked_in_at > cutoff ? :late : :present
      self.status = :half_day if work_minutes.positive? && work_minutes < WORK_DAY_MINUTES / 2
    end
  end
end
