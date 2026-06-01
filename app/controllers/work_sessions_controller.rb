class WorkSessionsController < ApplicationController
  before_action :set_task

  def index
    @sessions = @task.work_sessions.includes(:user).order(started_at: :desc)
    authorize WorkSession.new(task: @task)
  end

  def create
    @session = @task.work_sessions.new(work_session_params.merge(user: current_user))
    authorize @session
    if @session.save
      redirect_to @task, notice: "Work session logged."
    else
      redirect_to @task, alert: @session.errors.full_messages.to_sentence
    end
  end

  def update
    @session = WorkSession.find(params[:id])
    authorize @session
    if @session.update(work_session_params)
      redirect_to @task, notice: "Work session updated."
    else
      redirect_to @task, alert: @session.errors.full_messages.to_sentence
    end
  end

  def destroy
    @session = WorkSession.find(params[:id])
    authorize @session
    task = @session.task
    @session.destroy
    redirect_to task, notice: "Work session removed."
  end

  private

  def set_task
    @task = Task.find(params[:task_id])
  end

  def work_session_params
    params.require(:work_session).permit(:started_at, :ended_at, :notes)
  end
end
