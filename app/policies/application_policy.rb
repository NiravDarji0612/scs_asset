class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user   = user
    @record = record
  end

  def index?   = user.present?
  def show?    = user.present?
  def create?  = user&.manager_or_admin?
  def new?     = create?
  def update?  = user&.manager_or_admin?
  def edit?    = update?
  def destroy? = user&.admin?

  class Scope
    attr_reader :user, :scope

    def initialize(user, scope)
      @user  = user
      @scope = scope
    end

    def resolve = scope.all
  end
end
