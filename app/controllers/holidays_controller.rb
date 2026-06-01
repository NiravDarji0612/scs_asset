class HolidaysController < ApplicationController
  before_action :set_holiday, only: %i[show edit update destroy]

  def index
    authorize Holiday
    @holidays = Holiday.order(:date)
  end

  def show; authorize @holiday; end

  def new
    @holiday = Holiday.new
    authorize @holiday
  end

  def create
    @holiday = Holiday.new(holiday_params)
    authorize @holiday
    if @holiday.save
      redirect_to holidays_path, notice: "Holiday added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; authorize @holiday; end

  def update
    authorize @holiday
    if @holiday.update(holiday_params)
      redirect_to holidays_path, notice: "Updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @holiday
    @holiday.destroy
    redirect_to holidays_path, notice: "Removed."
  end

  private

  def set_holiday
    @holiday = Holiday.find(params[:id])
  end

  def holiday_params
    params.require(:holiday).permit(:name, :date, :recurring)
  end
end
