class Inventory < ApplicationRecord
  belongs_to :warehouse
  belongs_to :storage_zone
  belongs_to :product

  validates :quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :product_id, uniqueness: { scope: :storage_zone_id }
  validate :storage_zone_belongs_to_warehouse

  private

  def storage_zone_belongs_to_warehouse
    return if storage_zone.blank? || warehouse.blank?
    return if storage_zone.warehouse_id == warehouse_id

    errors.add(:storage_zone, "должна принадлежать выбранному складу")
  end
end
