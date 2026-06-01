class User < ApplicationRecord
  has_paper_trail

  devise :database_authenticatable, :registerable, :recoverable,
         :rememberable, :validatable, :trackable

  enum :role, { admin: 0, manager: 1, employee: 2 }, prefix: true

  belongs_to :department, optional: true

  has_one_attached :avatar

  has_many :project_memberships, dependent: :destroy
  has_many :projects, through: :project_memberships
  has_many :owned_projects, class_name: "Project", foreign_key: :owner_id, inverse_of: :owner, dependent: :nullify
  has_many :assigned_tasks, class_name: "Task", foreign_key: :assignee_id, inverse_of: :assignee, dependent: :nullify
  has_many :reported_tasks, class_name: "Task", foreign_key: :reporter_id, inverse_of: :reporter, dependent: :nullify
  has_many :task_comments, dependent: :destroy
  has_many :work_sessions, dependent: :destroy
  has_many :attendances, dependent: :destroy
  has_many :leave_requests, dependent: :destroy
  has_many :leave_balances, dependent: :destroy
  has_many :timesheets, dependent: :destroy
  has_many :notifications, dependent: :destroy

  validates :first_name, :last_name, presence: true

  scope :active,   -> { where(active: true) }
  scope :inactive, -> { where(active: false) }
  scope :search,   ->(q) { where("LOWER(first_name) LIKE :q OR LOWER(last_name) LIKE :q OR LOWER(email) LIKE :q", q: "%#{q.to_s.downcase}%") }

  def full_name
    [first_name, last_name].compact.join(" ").presence || email
  end

  def initials
    [first_name, last_name].compact.map { |s| s[0] }.join.upcase
  end

  def admin?    = role_admin?
  def manager?  = role_manager?
  def employee? = role_employee?

  def manager_or_admin? = admin? || manager?

  def self.ransackable_attributes(_auth = nil)
    %w[email first_name last_name role active job_title department_id created_at]
  end

  def self.ransackable_associations(_auth = nil)
    %w[department]
  end
end
