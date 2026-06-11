require "csv"

class ReportExporter
  def self.stock_levels(warehouse_ids)
    rows = Inventory.includes(:warehouse, :storage_zone, :product)
                    .where(warehouse_id: warehouse_ids)
                    .order("warehouses.name, storage_zones.code, products.name")

    CSV.generate(headers: true, col_sep: ";", encoding: "UTF-8") do |csv|
      csv << ["Склад", "Зона", "Товар", "SKU", "Количество"]
      rows.each do |inventory|
        csv << [
          inventory.warehouse.name,
          inventory.storage_zone.name,
          inventory.product.name,
          inventory.product.sku,
          inventory.quantity
        ]
      end
    end
  end

  def self.stock_movements(warehouse_ids)
    rows = StockMovement.includes(:warehouse, :product, :user, :from_storage_zone, :to_storage_zone)
                        .where(warehouse_id: warehouse_ids)
                        .order(created_at: :desc)

    CSV.generate(headers: true, col_sep: ";", encoding: "UTF-8") do |csv|
      csv << ["Дата", "Склад", "Товар", "Тип", "Количество", "Из зоны", "В зону", "Пользователь", "Комментарий"]
      rows.each do |movement|
        csv << [
          movement.created_at.strftime("%d.%m.%Y %H:%M"),
          movement.warehouse.name,
          movement.product.name,
          movement.movement_type,
          movement.quantity,
          movement.from_storage_zone&.name,
          movement.to_storage_zone&.name,
          movement.user&.email,
          movement.comment
        ]
      end
    end
  end

  def self.inventory_checks(warehouse_ids)
    rows = InventoryCheck.includes(:warehouse, :user)
                         .where(warehouse_id: warehouse_ids)
                         .order(created_at: :desc)

    CSV.generate(headers: true, col_sep: ";", encoding: "UTF-8") do |csv|
      csv << ["Дата", "Склад", "Статус", "Позиций", "Пользователь", "Завершена"]
      rows.each do |check|
        csv << [
          check.created_at.strftime("%d.%m.%Y %H:%M"),
          check.warehouse.name,
          check.status,
          check.inventory_check_items.count,
          check.user.email,
          check.completed_at&.strftime("%d.%m.%Y %H:%M")
        ]
      end
    end
  end
end
