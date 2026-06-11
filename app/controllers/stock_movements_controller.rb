class StockMovementsController < ApplicationController
  include Auditable

  before_action :load_dependencies, only: [:new, :create]

  def index
    authorize StockMovement
    @pagy, @stock_movements = pagy(policy_scope(StockMovement), limit: 15)
  end

  def new
    @stock_movement = StockMovement.new
    authorize @stock_movement
  end

  def create
    @stock_movement = StockMovement.new(stock_movement_params)
    @stock_movement.user = current_user
    authorize @stock_movement

    if @stock_movement.save
      log_audit(
        "stock_movement.created",
        auditable: @stock_movement,
        metadata: { warehouse_id: @stock_movement.warehouse_id, movement_type: @stock_movement.movement_type }
      )
      redirect_to stock_movements_path, notice: "Операция проведена."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def stock_movement_params
    params.require(:stock_movement).permit(
      :warehouse_id,
      :product_id,
      :movement_type,
      :quantity,
      :comment,
      :from_storage_zone_id,
      :to_storage_zone_id
    )
  end

  def load_dependencies
    warehouse_ids = current_user.accessible_warehouse_ids
    @warehouses = policy_scope(Warehouse).where(id: warehouse_ids).order(:name)
    @products = policy_scope(Product).order(:name)
    @storage_zones = StorageZone.where(warehouse_id: warehouse_ids).includes(:warehouse).order("warehouses.name, storage_zones.code")
  end
end
