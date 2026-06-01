module Api
  module V1
    class EmployeesController < BaseController
      def index
        users = policy_scope(User).order(:first_name)
        render json: users.as_json(only: %i[id first_name last_name email role job_title active])
      end

      def show
        user = User.find(params[:id])
        authorize user
        render json: user.as_json(only: %i[id first_name last_name email role job_title active department_id])
      end
    end
  end
end
