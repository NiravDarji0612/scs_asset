class TasksController < ApplicationController
  before_action :set_project, only: %i[index new create]
  before_action :set_task,    only: %i[show edit update destroy move]

  def index
    authorize @project, :show?
    @pagy, @tasks = pagy(@project.tasks.includes(:assignee).order(:position))
  end

  def show
    authorize @task
    @comments     = @task.task_comments.includes(:user).order(:created_at)
    @work_session = WorkSession.new
  end

  def new
    @task = @project.tasks.new
    authorize @task
  end

  def create
    @task = @project.tasks.new(task_params.merge(reporter: current_user))
    authorize @task
    if @task.save
      notify_assignee(@task)
      redirect_to project_path(@project), notice: "Task created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @task
  end

  def update
    authorize @task
    if @task.update(task_params)
      redirect_to @task, notice: "Task updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @task
    project = @task.project
    @task.destroy
    redirect_to project_path(project), notice: "Task removed."
  end

  def move
    authorize @task, :move?
    new_status   = params[:status]
    new_position = params[:position].to_i

    Task.transaction do
      @task.update!(status: new_status)
      others = Task.where(project_id: @task.project_id, status: new_status)
                   .where.not(id: @task.id).order(:position).to_a
      others.insert(new_position, @task)
      others.each_with_index { |t, i| t.update_column(:position, i) }
    end

    head :ok
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def set_task
    @task = Task.find(params[:id])
  end

  def task_params
    permitted = params.require(:task).permit(:title, :description, :status, :priority,
                                             :assignee_id, :due_date, :estimated_hours,
                                             labels: [], attachments: [])
    if permitted[:labels].is_a?(Array) && permitted[:labels].length == 1
      permitted[:labels] = permitted[:labels].first.to_s.split(",").map(&:strip).reject(&:blank?)
    end
    permitted
  end

  def notify_assignee(task)
    return unless task.assignee_id && task.assignee_id != current_user.id

    NotifyUserJob.perform_later(
      task.assignee_id,
      title: "New task assigned: #{task.title}",
      body:  "You were assigned to a task in #{task.project.name}.",
      url:   task_url(task)
    )
  end
end
