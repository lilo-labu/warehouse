class UserPolicy < ApplicationPolicy
  def index?
    user.administrator? || user.owner?
  end

  def new?
    create?
  end

  def create?
    user.administrator? || user.owner?
  end

  def edit?
    update?
  end

  def update?
    return false if record == user && role_change_requested?
    return true if user.administrator?

    user.owner? && user.manages_user?(record)
  end

  def block?
    update? && !record.administrator? && record != user
  end

  def unblock?
    block?
  end

  class Scope < Scope
    def resolve
      if user.administrator?
        return scope.order(:email)
      end

      if user.owner?
        warehouse_ids = user.owned_warehouses.select(:id)
        return scope.joins(:warehouse_assignments)
                    .where(role: [User.roles[:manager], User.roles[:warehouse_worker]])
                    .where(warehouse_assignments: { warehouse_id: warehouse_ids })
                    .distinct
                    .order(:email)
      end

      scope.none
    end
  end

  private

  def role_change_requested?
    false
  end
end
