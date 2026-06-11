class StockMovementPolicy < ApplicationPolicy
  def index?
    true
  end

  def create?
    user.can_operate_stock?
  end

  class Scope < Scope
    def resolve
      scoped = scope.includes(:warehouse, :product, :user).order(created_at: :desc)
      return scoped if user.administrator?

      warehouse_ids = user.accessible_warehouse_ids
      return scoped.none if warehouse_ids.empty?

      scoped.where(warehouse_id: warehouse_ids)
    end
  end
end
