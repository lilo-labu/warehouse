class ProductPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    visible_product?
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
      scoped = scope.includes(:category)
      return scoped if user.administrator? || user.manager?

      warehouse_ids = user.accessible_warehouse_ids
      return scoped.none if warehouse_ids.empty?

      scoped.joins(:inventories).where(inventories: { warehouse_id: warehouse_ids }).distinct
    end
  end

  private

  def visible_product?
    return true if user.administrator? || user.manager?

    warehouse_ids = user.accessible_warehouse_ids
    return false if warehouse_ids.empty?

    record.inventories.exists?(warehouse_id: warehouse_ids)
  end
end
