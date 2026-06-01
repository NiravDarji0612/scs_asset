class DepartmentsController < ApplicationController
  before_action :set_department, only: %i[show edit update destroy]

  def index
    authorize Department
    @pagy, @departments = pagy(Department.includes(:manager).order(:name))
  end

  def show
    authorize @department
  end

  def new
    @department = Department.new
    authorize @department
  end

  def create
    @department = Department.new(department_params)
    authorize @department
    if @department.save
      redirect_to departments_path, notice: "Department created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @department
  end

  def update
    authorize @department
    if @department.update(department_params)
      redirect_to @department, notice: "Department updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @department
    @department.destroy
    redirect_to departments_path, notice: "Department removed."
  end

  private

  def set_department
    @department = Department.find(params[:id])
  end

  def department_params
    params.require(:department).permit(:name, :description, :manager_id)
  end
end
