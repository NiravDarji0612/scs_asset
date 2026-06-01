module Api
  module V1
    class NotificationsController < BaseController
      def index
        render json: policy_scope(Notification).recent.limit(50)
      end
    end
  end
end
