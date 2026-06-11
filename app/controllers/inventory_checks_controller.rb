class InventoryChecksController < ApplicationController
  include Auditable

  before_action :set_warehouse
  before_action :set_inventory_check, only: [:show, :edit, :update, :complete]

  def index
    authorize @warehouse, :show?
    @inventory_checks = policy_scope(InventoryCheck).where(warehouse: @warehouse)
  end

  def show
    authorize @inventory_check
  end

  def new
    authorize InventoryCheck.new(warehouse: @warehouse)
    @inventory_check = @warehouse.inventory_checks.build(user: current_user)
  end

  def create
    @inventory_check = @warehouse.inventory_checks.build(
      user: current_user,
      notes: params.dig(:inventory_check, :notes)
    )
    authorize @inventory_check
    build_check_items!

    if @inventory_check.save
      log_audit("inventory_check.created", auditable: @inventory_check, metadata: { warehouse_id: @warehouse.id })
      redirect_to edit_warehouse_inventory_check_path(@warehouse, @inventory_check), notice: "Инвентаризация начата. Заполните фактические остатки."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @inventory_check
  end

  def update
    authorize @inventory_check

    if @inventory_check.update(inventory_check_params)
      redirect_to warehouse_inventory_check_path(@warehouse, @inventory_check), notice: "Инвентаризация обновлена."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def complete
    authorize @inventory_check, :complete?

    if @inventory_check.complete!(actor: current_user)
      redirect_to warehouse_inventory_check_path(@warehouse, @inventory_check), notice: "Инвентаризация завершена, остатки скорректированы."
    else
      redirect_to warehouse_inventory_check_path(@warehouse, @inventory_check), alert: "Не удалось завершить инвентаризацию."
    end
  end

  private

  def set_warehouse
    @warehouse = Warehouse.find(params[:warehouse_id])
  end

  def set_inventory_check
    @inventory_check = @warehouse.inventory_checks.find(params[:id])
  end

  def inventory_check_params
    params.require(:inventory_check).permit(
      :notes,
      inventory_check_items_attributes: [:id, :actual_quantity]
    )
  end

  def build_check_items!
    @warehouse.inventories.includes(:product, :storage_zone).find_each do |inventory|
      @inventory_check.inventory_check_items.build(
        product: inventory.product,
        storage_zone: inventory.storage_zone,
        expected_quantity: inventory.quantity
      )
    end
  end
end
