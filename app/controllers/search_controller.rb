class SearchController < ApplicationController
  def index
    @query = params[:q].to_s.strip
    if @query.present?
      like = "%#{@query.downcase}%"
      @employees = policy_scope(User).where("LOWER(first_name||' '||last_name||' '||email) LIKE ?", like).limit(10)
      @projects  = policy_scope(Project).where("LOWER(name) LIKE ?", like).limit(10)
      @tasks     = policy_scope(Task).where("LOWER(title) LIKE ?", like).limit(10)
    else
      @employees = @projects = @tasks = []
    end
  end
end
