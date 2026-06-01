module Api
  module V1
    class AttendancesController < BaseController
      def index
        render json: policy_scope(Attendance).order(work_date: :desc).limit(100)
      end

      def create
        att = current_user.attendances.find_or_initialize_by(work_date: Date.current)
        if params[:action_type] == "check_out"
          att.update!(checked_out_at: Time.current)
        else
          att.checked_in_at ||= Time.current
          att.save!
        end
        render json: att
      end
    end
  end
end
