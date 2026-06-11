class AnalyticsController < ApplicationController
  def index
    authorize :analytics, :index?, policy_class: AnalyticsPolicy

    warehouse_ids = current_user.accessible_warehouse_ids
    @warehouses_count = warehouse_ids.size
    @products_count = Inventory.where(warehouse_id: warehouse_ids).select(:product_id).distinct.count
    @total_stock = Inventory.where(warehouse_id: warehouse_ids).sum(:quantity)
    @movements_30d = StockMovement.where(warehouse_id: warehouse_ids, created_at: 30.days.ago..)
    @inbound_30d = @movements_30d.inbound.count
    @outbound_30d = @movements_30d.outbound.count
    @transfer_30d = @movements_30d.transfer.count
    @recent_movements = @movements_30d.includes(:warehouse, :product, :user).order(created_at: :desc).limit(8)
    @low_stock = Inventory.includes(:product, :warehouse, :storage_zone)
                          .where(warehouse_id: warehouse_ids)
                          .where("quantity <= 5")
                          .order(:quantity)
                          .limit(10)
    @inventory_checks_count = InventoryCheck.where(warehouse_id: warehouse_ids).count
    @staff_count = WarehouseAssignment.where(warehouse_id: warehouse_ids).select(:user_id).distinct.count
  end
end
