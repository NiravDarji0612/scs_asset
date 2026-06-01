class Holiday < ApplicationRecord
  validates :name, :date, presence: true
  validates :date, uniqueness: true

  scope :upcoming, -> { where("date >= ?", Date.current).order(:date) }
end
