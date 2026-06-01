module Api
  module V1
    class AuthController < ActionController::API
      def login
        user = User.find_by(email: params[:email].to_s.downcase)
        if user&.valid_password?(params[:password]) && user.active
          token = SecureRandom.hex(24)
          Rails.cache.write("api_token:#{Digest::SHA256.hexdigest(token)}", user.id, expires_in: 24.hours)
          render json: { token: token, user: { id: user.id, email: user.email, role: user.role, name: user.full_name } }
        else
          render json: { error: "Invalid credentials" }, status: :unauthorized
        end
      end

      def logout
        token = request.headers["Authorization"].to_s.sub(/^Bearer /, "")
        Rails.cache.delete("api_token:#{Digest::SHA256.hexdigest(token)}") if token.present?
        head :no_content
      end
    end
  end
end
