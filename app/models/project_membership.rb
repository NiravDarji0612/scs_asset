class ProjectMembership < ApplicationRecord
  enum :role, { contributor: 0, lead: 1, viewer: 2 }, prefix: true

  belongs_to :project
  belongs_to :user

  validates :user_id, uniqueness: { scope: :project_id }
end
