class Project < ApplicationRecord
  has_paper_trail

  enum :status, { planning: 0, active: 1, on_hold: 2, completed: 3, cancelled: 4 }, prefix: true

  belongs_to :owner, class_name: "User", optional: true
  belongs_to :department, optional: true

  has_many :project_memberships, dependent: :destroy
  has_many :members, through: :project_memberships, source: :user
  has_many :tasks, dependent: :destroy
  has_many :timesheets, dependent: :nullify

  has_many_attached :attachments

  validates :name, presence: true
  validates :code, uniqueness: true, allow_blank: true
  validate  :dates_in_order

  scope :for_user, ->(user) {
    return all if user.admin?
    left_joins(:project_memberships)
      .where("projects.owner_id = :id OR project_memberships.user_id = :id", id: user.id)
      .distinct
  }

  def progress_percentage
    return 0 if tasks.empty?

    (tasks.where(status: :done).count.to_f / tasks.count * 100).round
  end
  alias_method :completion_pct, :progress_percentage

  def total_estimated_hours = tasks.sum(:estimated_hours)
  def total_actual_hours    = tasks.sum(:actual_hours)

  def self.ransackable_attributes(_ = nil)
    %w[name code status start_date end_date department_id owner_id created_at]
  end

  def self.ransackable_associations(_ = nil)
    %w[owner department members tasks]
  end

  private

  def dates_in_order
    return if start_date.blank? || end_date.blank?

    errors.add(:end_date, "must be after start date") if end_date < start_date
  end
end
