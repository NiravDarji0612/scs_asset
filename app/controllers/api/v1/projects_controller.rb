module Api
  module V1
    class ProjectsController < BaseController
      def index
        projects = policy_scope(Project).order(:name)
        render json: projects.as_json(only: %i[id name code status start_date end_date])
      end

      def show
        project = Project.find(params[:id])
        authorize project
        render json: project.as_json(only: %i[id name code description status start_date end_date],
                                     include: { tasks: { only: %i[id title status priority due_date] } })
      end
    end
  end
end
