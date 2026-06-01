class TaskCommentsController < ApplicationController
  before_action :set_task, only: %i[create]

  def create
    @comment = @task.task_comments.new(comment_params.merge(user: current_user))
    authorize @comment
    if @comment.save
      redirect_to @task, notice: "Comment added."
    else
      redirect_to @task, alert: "Failed to add comment."
    end
  end

  def destroy
    @comment = TaskComment.find(params[:id])
    authorize @comment
    task = @comment.task
    @comment.destroy
    redirect_to task, notice: "Comment deleted."
  end

  private

  def set_task
    @task = Task.find(params[:task_id])
  end

  def comment_params
    params.require(:task_comment).permit(:body)
  end
end
