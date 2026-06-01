module Api
  module V1
    class LeaveRequestsController < BaseController
      def index
        render json: policy_scope(LeaveRequest).order(created_at: :desc).limit(100)
      end

      def show
        lr = LeaveRequest.find(params[:id])
        authorize lr
        render json: lr
      end

      def create
        lr = current_user.leave_requests.new(params.require(:leave_request).permit(:leave_type_id, :start_date, :end_date, :reason))
        authorize lr
        lr.save!
        render json: lr, status: :created
      end
    end
  end
end
