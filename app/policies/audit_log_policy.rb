class AuditLogPolicy < ApplicationPolicy
  def index?
    user.administrator? || user.owner? || user.manager?
  end

  class Scope < Scope
    def resolve
      scoped = scope.recent.includes(:user, :auditable)
      return scoped if user.administrator?

      warehouse_ids = user.accessible_warehouse_ids
      return scoped.none if warehouse_ids.empty?

      scoped.where("metadata ->> 'warehouse_id' IN (?)", warehouse_ids.map(&:to_s))
            .or(scoped.where(auditable_type: "Warehouse", auditable_id: warehouse_ids))
    end
  end
end
