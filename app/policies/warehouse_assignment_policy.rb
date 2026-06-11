class WarehouseAssignmentPolicy < ApplicationPolicy
  def index?
    user.administrator? || user.owner? && user.owned_warehouses.exists?(id: record.id)
  end

  def create?
    index?
  end

  def destroy?
    index?
  end
end
