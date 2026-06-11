class InventoryCheckPolicy < ApplicationPolicy
  def index?
    user.manages_warehouse?(record.is_a?(Warehouse) ? record : record.warehouse)
  end

  def show?
    index?
  end

  def create?
    user.can_operate_stock? && user.manages_warehouse?(record.is_a?(Warehouse) ? record : record.warehouse)
  end

  def update?
    create? && record.draft?
  end

  def complete?
    update?
  end

  class Scope < Scope
    def resolve
      warehouse_ids = user.accessible_warehouse_ids
      return scope.none if warehouse_ids.empty?

      scope.where(warehouse_id: warehouse_ids).recent
    end
  end
end
