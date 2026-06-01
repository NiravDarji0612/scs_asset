module Api
  module V1
    class TasksController < BaseController
      before_action :set_project, only: %i[index create]
      before_action :set_task,    only: %i[show update destroy move]

      def index
        authorize @project, :show?
        render json: @project.tasks.order(:position).as_json(only: %i[id title status priority position assignee_id])
      end

      def show
        authorize @task
        render json: @task.as_json(only: %i[id title description status priority position estimated_hours actual_hours due_date])
      end

      def create
        @task = @project.tasks.new(task_params.merge(reporter: current_user))
        authorize @task
        @task.save!
        render json: @task, status: :created
      end

      def update
        authorize @task
        @task.update!(task_params)
        render json: @task
      end

      def destroy
        authorize @task
        @task.destroy
        head :no_content
      end

      def move
        authorize @task, :move?
        @task.update!(status: params[:status], position: params[:position])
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
        params.require(:task).permit(:title, :description, :status, :priority, :assignee_id, :due_date, :estimated_hours, labels: [])
      end
    end
  end
end
