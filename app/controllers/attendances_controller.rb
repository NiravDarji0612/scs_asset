class AttendancesController < ApplicationController
  before_action :set_attendance, only: %i[show edit update destroy]

  def index
    @q = policy_scope(Attendance).ransack(params[:q])
    @pagy, @attendances = pagy(@q.result.includes(:user).order(work_date: :desc))
  end

  def show
    authorize @attendance
  end

  def check_in
    att = current_user.attendances.find_or_create_by!(work_date: Date.current)
    att.update!(checked_in_at: Time.current) if att.checked_in_at.blank?
    redirect_back(fallback_location: dashboard_path, notice: "Checked in.")
  end

  def check_out
    att = current_user.attendances.find_by(work_date: Date.current)
    if att && att.checked_in_at.present?
      att.update!(checked_out_at: Time.current)
      redirect_back(fallback_location: dashboard_path, notice: "Checked out.")
    else
      redirect_back(fallback_location: dashboard_path, alert: "Please check-in first.")
    end
  end

  def report
    authorize Attendance
    @from = Date.parse(params[:from]) rescue Date.current.beginning_of_month
    @to   = Date.parse(params[:to])   rescue Date.current.end_of_month
    @records = policy_scope(Attendance).where(work_date: @from..@to).includes(:user)
                                       .order(:work_date)
  end

  def edit
    authorize @attendance
  end

  def update
    authorize @attendance
    if @attendance.update(attendance_params.merge(overridden_by: current_user))
      redirect_to attendances_path, notice: "Attendance updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @attendance
    @attendance.destroy
    redirect_to attendances_path, notice: "Attendance removed."
  end

  private

  def set_attendance
    @attendance = Attendance.find(params[:id])
  end

  def attendance_params
    params.require(:attendance).permit(:checked_in_at, :checked_out_at, :status, :notes, :work_date)
  end
end
