class InventoryCheckItem < ApplicationRecord
  belongs_to :inventory_check
  belongs_to :product
  belongs_to :storage_zone

  validates :expected_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :actual_quantity, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :product_id, uniqueness: { scope: [:inventory_check_id, :storage_zone_id] }

  def difference
    return nil if actual_quantity.nil?

    actual_quantity - expected_quantity
  end
end
