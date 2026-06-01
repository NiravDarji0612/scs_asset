class ApplicationController < ActionController::Base
  include Pundit::Authorization
  include Pagy::Backend

  before_action :authenticate_user!
  before_action :set_paper_trail_whodunnit
  before_action :set_unread_notifications_count

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

  helper_method :current_employee

  protected

  def current_employee = current_user

  def after_sign_in_path_for(_resource)
    dashboard_path
  end

  private

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_back(fallback_location: root_path)
  end

  def record_not_found
    flash[:alert] = "Record not found."
    redirect_back(fallback_location: root_path)
  end

  def set_unread_notifications_count
    return unless current_user

    @unread_notifications_count = current_user.notifications.unread.count
  end
end
