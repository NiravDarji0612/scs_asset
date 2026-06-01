class ProjectsController < ApplicationController
  before_action :set_project, only: %i[show edit update destroy board burndown]

  def index
    @q = policy_scope(Project).ransack(params[:q])
    @pagy, @projects = pagy(@q.result.includes(:owner, :department))
  end

  def show
    authorize @project
    @tasks = @project.tasks.includes(:assignee).order(:position)
  end

  def board
    authorize @project, :board?
    @columns = Task::STATUSES.keys.index_with do |status|
      @project.tasks.where(status: status).includes(:assignee).order(:position)
    end
  end

  def burndown
    authorize @project, :burndown?
    @estimated = @project.total_estimated_hours
    @actual    = @project.total_actual_hours
    @daily_actual = @project.tasks.joins(:work_sessions)
                                   .group("DATE(work_sessions.started_at)")
                                   .sum("work_sessions.duration_minutes / 60.0")
    @progress = @project.progress_percentage
  end

  def new
    @project = Project.new
    authorize @project
  end

  def create
    @project = Project.new(project_params.merge(owner: current_user))
    authorize @project
    if @project.save
      redirect_to @project, notice: "Project created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @project
  end

  def update
    authorize @project
    if @project.update(project_params)
      redirect_to @project, notice: "Project updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @project
    @project.destroy
    redirect_to projects_path, notice: "Project removed."
  end

  private

  def set_project
    @project = Project.find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :code, :description, :status,
                                    :start_date, :end_date, :department_id,
                                    member_ids: [], attachments: [])
  end
end
