module Api
  module V1
    class BaseController < ActionController::API
      include Pundit::Authorization

      before_action :authenticate_request!

      rescue_from ActiveRecord::RecordNotFound,   with: :render_not_found
      rescue_from Pundit::NotAuthorizedError,     with: :render_forbidden
      rescue_from ActiveRecord::RecordInvalid,    with: :render_invalid

      attr_reader :current_user

      private

      def authenticate_request!
        token = request.headers["Authorization"].to_s.sub(/^Bearer /, "")
        user_id = Rails.cache.read("api_token:#{Digest::SHA256.hexdigest(token)}") if token.present?
        @current_user = User.find_by(id: user_id) if user_id
        return if @current_user

        render(json: { error: "Unauthorized" }, status: :unauthorized)
      end

      def render_not_found = render(json: { error: "Not found" }, status: :not_found)
      def render_forbidden = render(json: { error: "Forbidden" }, status: :forbidden)
      def render_invalid(e) = render(json: { errors: e.record.errors }, status: :unprocessable_entity)
    end
  end
end
