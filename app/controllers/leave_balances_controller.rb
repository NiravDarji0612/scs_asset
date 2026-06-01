class LeaveBalancesController < ApplicationController
  def index
    authorize LeaveBalance
    @year = params[:year]&.to_i || Date.current.year
    @balances = if current_user.manager_or_admin?
                  LeaveBalance.includes(:user, :leave_type).where(year: @year).order("users.first_name")
                              .references(:user)
                else
                  LeaveBalance.includes(:leave_type).where(user: current_user, year: @year)
                end
  end

  def update
    @balance = LeaveBalance.find(params[:id])
    authorize @balance
    if @balance.update(balance_params)
      redirect_to leave_balances_path, notice: "Updated."
    else
      redirect_to leave_balances_path, alert: @balance.errors.full_messages.to_sentence
    end
  end

  private

  def balance_params
    params.require(:leave_balance).permit(:balance_days)
  end
end
