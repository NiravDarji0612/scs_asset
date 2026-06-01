class LeaveTypesController < ApplicationController
  before_action :set_leave_type, only: %i[show edit update destroy]

  def index
    authorize LeaveType
    @leave_types = LeaveType.order(:name)
  end

  def show; authorize @leave_type; end

  def new
    @leave_type = LeaveType.new
    authorize @leave_type
  end

  def create
    @leave_type = LeaveType.new(leave_type_params)
    authorize @leave_type
    if @leave_type.save
      redirect_to leave_types_path, notice: "Leave type created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; authorize @leave_type; end

  def update
    authorize @leave_type
    if @leave_type.update(leave_type_params)
      redirect_to leave_types_path, notice: "Updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @leave_type
    @leave_type.destroy
    redirect_to leave_types_path, notice: "Removed."
  end

  private

  def set_leave_type
    @leave_type = LeaveType.find(params[:id])
  end

  def leave_type_params
    params.require(:leave_type).permit(:name, :default_balance_days, :paid)
  end
end
