class LeaveRequestsController < ApplicationController
  before_action :set_leave_request, only: %i[show edit update destroy approve reject]

  def index
    @q = policy_scope(LeaveRequest).ransack(params[:q])
    @pagy, @leave_requests = pagy(@q.result.includes(:user, :leave_type).order(created_at: :desc))
  end

  def show
    authorize @leave_request
  end

  def new
    @leave_request = current_user.leave_requests.new
    authorize @leave_request
  end

  def create
    @leave_request = current_user.leave_requests.new(leave_request_params)
    authorize @leave_request
    if @leave_request.save
      notify_managers(@leave_request)
      redirect_to leave_requests_path, notice: "Leave requested."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @leave_request
  end

  def update
    authorize @leave_request
    if @leave_request.update(leave_request_params)
      redirect_to @leave_request, notice: "Leave request updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @leave_request
    @leave_request.destroy
    redirect_to leave_requests_path, notice: "Leave request removed."
  end

  def approve
    authorize @leave_request
    @leave_request.update!(status: :approved, reviewer: current_user, reviewer_notes: params[:notes], reviewed_at: Time.current)
    NotifyUserJob.perform_later(@leave_request.user_id,
      title: "Leave approved",
      body:  "Your leave from #{@leave_request.start_date} to #{@leave_request.end_date} was approved.",
      url:   leave_request_url(@leave_request))
    redirect_to @leave_request, notice: "Approved."
  end

  def reject
    authorize @leave_request
    @leave_request.update!(status: :rejected, reviewer: current_user, reviewer_notes: params[:notes], reviewed_at: Time.current)
    NotifyUserJob.perform_later(@leave_request.user_id,
      title: "Leave rejected",
      body:  "Your leave request was rejected.",
      url:   leave_request_url(@leave_request))
    redirect_to @leave_request, notice: "Rejected."
  end

  private

  def set_leave_request
    @leave_request = LeaveRequest.find(params[:id])
  end

  def leave_request_params
    params.require(:leave_request).permit(:leave_type_id, :start_date, :end_date, :reason)
  end

  def notify_managers(leave)
    User.where(role: %i[admin manager]).find_each do |mgr|
      NotifyUserJob.perform_later(mgr.id,
        title: "Leave request from #{leave.user.full_name}",
        body:  "#{leave.duration_label}",
        url:   leave_request_url(leave))
    end
  end
end
