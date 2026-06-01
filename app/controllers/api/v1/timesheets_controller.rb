module Api
  module V1
    class TimesheetsController < BaseController
      def index
        render json: policy_scope(Timesheet).order(work_date: :desc).limit(100)
      end

      def create
        ts = current_user.timesheets.new(params.require(:timesheet).permit(:work_date, :hours, :description, :project_id, :task_id))
        authorize ts
        ts.save!
        render json: ts, status: :created
      end
    end
  end
end
