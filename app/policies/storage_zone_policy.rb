class StorageZonePolicy < ApplicationPolicy
  def index?
    user.manages_warehouse?(record.is_a?(Warehouse) ? record : record.warehouse)
  end

  def show?
    index?
  end

  def create?
    user.manager? && user.manages_warehouse?(record.is_a?(Warehouse) ? record : record.warehouse)
  end

  def update?
    create?
  end

  def destroy?
    create?
  end

  class Scope < Scope
    def resolve
      warehouse_ids = user.accessible_warehouse_ids
      return scope.none if warehouse_ids.empty?

      scope.where(warehouse_id: warehouse_ids)
    end
  end
end
