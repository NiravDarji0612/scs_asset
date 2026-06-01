class EmployeesController < ApplicationController
  before_action :set_employee, only: %i[show edit update destroy deactivate activate]

  def index
    authorize User
    @q     = policy_scope(User).ransack(params[:q])
    @pagy, @employees = pagy(@q.result.includes(:department).order(:first_name))
  end

  def show
    authorize @employee
  end

  def new
    @employee = User.new
    authorize @employee
  end

  def create
    @employee = User.new(employee_params)
    authorize @employee
    @employee.password ||= SecureRandom.alphanumeric(12)

    if @employee.save
      WelcomeMailer.welcome(@employee, @employee.password).deliver_later
      redirect_to employees_path, notice: "Employee created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @employee
  end

  def update
    authorize @employee
    if @employee.update(employee_params.except(:password, :password_confirmation).merge(password_attrs))
      redirect_to @employee, notice: "Employee updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @employee
    @employee.destroy
    redirect_to employees_path, notice: "Employee removed."
  end

  def deactivate
    authorize @employee
    @employee.update(active: false)
    redirect_to @employee, notice: "Employee deactivated."
  end

  def activate
    authorize @employee
    @employee.update(active: true)
    redirect_to @employee, notice: "Employee activated."
  end

  private

  def set_employee
    @employee = User.find(params[:id])
  end

  def employee_params
    params.require(:user).permit(:first_name, :last_name, :email, :phone, :job_title,
                                 :role, :department_id, :avatar, :password, :password_confirmation)
  end

  def password_attrs
    pw = params.dig(:user, :password)
    pw.present? ? { password: pw, password_confirmation: params.dig(:user, :password_confirmation) } : {}
  end
end
