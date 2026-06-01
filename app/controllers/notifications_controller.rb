class NotificationsController < ApplicationController
  before_action :set_notification, only: %i[show destroy mark_read]

  def index
    @pagy, @notifications = pagy(policy_scope(Notification).recent)
  end

  def show
    authorize @notification
    @notification.mark_read!
    redirect_to @notification.url.presence || notifications_path
  end

  def destroy
    authorize @notification
    @notification.destroy
    redirect_to notifications_path
  end

  def mark_read
    authorize @notification
    @notification.mark_read!
    head :ok
  end

  def mark_all_read
    policy_scope(Notification).unread.update_all(read_at: Time.current)
    redirect_to notifications_path
  end

  private

  def set_notification
    @notification = Notification.find(params[:id])
  end
end
