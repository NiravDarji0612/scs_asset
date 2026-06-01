class NotifyUserJob < ApplicationJob
  queue_as :default

  def perform(user_id, title:, body: nil, url: nil, category: "general", email: true)
    user = User.find_by(id: user_id)
    return unless user

    notification = user.notifications.create!(title:, body:, url:, category:)
    NotificationMailer.notify(notification).deliver_later if email
  end
end
