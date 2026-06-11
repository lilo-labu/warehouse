class StorageZonesController < ApplicationController
  include Auditable

  before_action :set_warehouse
  before_action :set_storage_zone, only: [:edit, :update, :destroy]

  def index
    authorize @warehouse, :show?
    @storage_zones = @warehouse.storage_zones.order(:code)
  end

  def new
    @storage_zone = @warehouse.storage_zones.build
    authorize @storage_zone
  end

  def create
    @storage_zone = @warehouse.storage_zones.build(storage_zone_params)
    authorize @storage_zone

    if @storage_zone.save
      log_audit("storage_zone.created", auditable: @storage_zone, metadata: { warehouse_id: @warehouse.id })
      redirect_to warehouse_storage_zones_path(@warehouse), notice: "Зона хранения создана."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @storage_zone
  end

  def update
    authorize @storage_zone

    if @storage_zone.update(storage_zone_params)
      log_audit("storage_zone.updated", auditable: @storage_zone, metadata: { warehouse_id: @warehouse.id })
      redirect_to warehouse_storage_zones_path(@warehouse), notice: "Зона хранения обновлена."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @storage_zone
    @storage_zone.destroy
    log_audit("storage_zone.deleted", auditable: @storage_zone, metadata: { warehouse_id: @warehouse.id })
    redirect_to warehouse_storage_zones_path(@warehouse), notice: "Зона хранения удалена."
  end

  private

  def set_warehouse
    @warehouse = Warehouse.find(params[:warehouse_id])
  end

  def set_storage_zone
    @storage_zone = @warehouse.storage_zones.find(params[:id])
  end

  def storage_zone_params
    params.require(:storage_zone).permit(:name, :code, :description)
  end
end
