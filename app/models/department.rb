class Department < ApplicationRecord
  has_paper_trail

  belongs_to :manager, class_name: "User", optional: true
  has_many :users, dependent: :nullify
  has_many :projects, dependent: :nullify

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  def self.ransackable_attributes(_ = nil) = %w[name description created_at]
end
