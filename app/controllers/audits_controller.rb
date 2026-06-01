class AuditsController < ApplicationController
  before_action :require_admin

  def index
    @pagy, @versions = pagy(PaperTrail::Version.order(created_at: :desc))
  end

  def show
    @version = PaperTrail::Version.find(params[:id])
  end

  private

  def require_admin
    redirect_to root_path, alert: "Forbidden" unless current_user&.admin?
  end
end
