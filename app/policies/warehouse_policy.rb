class WarehousePolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    accessible_warehouse?
  end

  def create?
    user.administrator?
  end

  def update?
    user.administrator? || (user.owner? && record.owner_id == user.id)
  end

  def destroy?
    user.administrator?
  end

  def assign_owner?
    user.administrator?
  end

  def manage_staff?
    user.administrator? || (user.owner? && record.owner_id == user.id)
  end

  class Scope < Scope
    def resolve
      return scope.all if user.administrator?
      return user.owned_warehouses if user.owner?

      warehouse_ids = user.assigned_warehouses.pluck(:id)
      return scope.where(id: warehouse_ids) if warehouse_ids.any?

      scope.none
    end
  end

  private

  def accessible_warehouse?
    return true if user.administrator?

    user.accessible_warehouse_ids.include?(record.id)
  end
end
