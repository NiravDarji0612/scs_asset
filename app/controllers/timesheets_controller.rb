class TimesheetsController < ApplicationController
  before_action :set_timesheet, only: %i[show edit update destroy approve reject]

  def index
    @q = policy_scope(Timesheet).ransack(params[:q])
    @pagy, @timesheets = pagy(@q.result.includes(:project, :task, :user).order(work_date: :desc))
  end

  def show; authorize @timesheet; end

  def new
    @timesheet = current_user.timesheets.new(work_date: Date.current)
    authorize @timesheet
  end

  def create
    @timesheet = current_user.timesheets.new(timesheet_params)
    authorize @timesheet
    if @timesheet.save
      redirect_to timesheets_path, notice: "Logged."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; authorize @timesheet; end

  def update
    authorize @timesheet
    if @timesheet.update(timesheet_params)
      redirect_to timesheets_path, notice: "Updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @timesheet
    @timesheet.destroy
    redirect_to timesheets_path, notice: "Removed."
  end

  def approve
    authorize @timesheet
    @timesheet.update!(status: :approved, approver: current_user, approved_at: Time.current)
    redirect_to timesheets_path, notice: "Approved."
  end

  def reject
    authorize @timesheet
    @timesheet.update!(status: :rejected, approver: current_user, approved_at: Time.current)
    redirect_to timesheets_path, notice: "Rejected."
  end

  private

  def set_timesheet
    @timesheet = Timesheet.find(params[:id])
  end

  def timesheet_params
    params.require(:timesheet).permit(:work_date, :hours, :description, :project_id, :task_id, :status)
  end
end
