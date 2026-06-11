class CategoryPolicy < ApplicationPolicy
  def index?
    user.administrator? || user.owner? || user.manager?
  end

  def create?
    user.manager?
  end

  def update?
    user.manager?
  end

  def destroy?
    user.manager?
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
