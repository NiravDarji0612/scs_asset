class DashboardController < ApplicationController
  def index
    @today_attendance = current_user.attendances.find_or_initialize_by(work_date: Date.current)
    @my_open_tasks    = current_user.assigned_tasks.where.not(status: :done).order(:due_date).limit(8)
    @my_projects      = Project.for_user(current_user).order(updated_at: :desc).limit(6)
    @upcoming_leaves  = LeaveRequest.where(user: current_user, status: :approved)
                                     .where("end_date >= ?", Date.current)
                                     .order(:start_date).limit(5)
    @upcoming_holidays = Holiday.upcoming.limit(5)

    @attendance_chart = current_user.attendances
                                     .where(work_date: 30.days.ago.to_date..Date.current)
                                     .group(:work_date)
                                     .sum(:work_minutes)
                                     .transform_values { |m| (m / 60.0).round(2) }

    if current_user.manager_or_admin?
      @team_summary = User.active.group(:role).count
      @project_status = Project.group(:status).count
    end
  end
end
