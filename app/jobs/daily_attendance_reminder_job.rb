class DailyAttendanceReminderJob < ApplicationJob
  queue_as :low

  def perform
    return if Holiday.exists?(date: Date.current)
    return unless (1..5).cover?(Date.current.wday)

    User.active.find_each do |u|
      already = u.attendances.exists?(work_date: Date.current)
      next if already

      NotifyUserJob.perform_later(u.id,
        title: "Don't forget to check-in",
        body:  "Have a productive day!",
        url:   Rails.application.routes.url_helpers.dashboard_url(host: ENV.fetch("APP_HOST", "localhost:3000")))
    end
  end
end
