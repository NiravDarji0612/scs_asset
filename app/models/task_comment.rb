class TaskComment < ApplicationRecord
  belongs_to :task
  belongs_to :user

  validates :body, presence: true

  after_create_commit :notify_mentions

  def mentions
    body.to_s.scan(/@([a-zA-Z0-9._%+-]+)/).flatten
  end

  private

  def notify_mentions
    mentions.each do |handle|
      user = User.where("LOWER(email) LIKE ?", "#{handle.downcase}%").first
      next unless user

      NotifyUserJob.perform_later(
        user.id,
        title: "You were mentioned",
        body:  "#{self.user.full_name} mentioned you in a task comment.",
        url:   Rails.application.routes.url_helpers.task_path(task)
      )
    end
  end
end
