class TaskDeadlineReminderJob < ApplicationJob
  queue_as :low

  def perform
    Task.where(due_date: Date.current..Date.current + 2)
        .where.not(status: :done)
        .find_each do |task|
      next unless task.assignee_id

      NotifyUserJob.perform_later(task.assignee_id,
        title: "Task due soon: #{task.title}",
        body:  "Due #{task.due_date}",
        url:   Rails.application.routes.url_helpers.task_url(task, host: ENV.fetch("APP_HOST", "localhost:3000")))
    end
  end
end
