class StockMovement < ApplicationRecord
  MOVEMENT_TYPES = %w[inbound outbound transfer].freeze

  scope :inbound, -> { where(movement_type: "inbound") }
  scope :outbound, -> { where(movement_type: "outbound") }
  scope :transfer, -> { where(movement_type: "transfer") }

  belongs_to :warehouse
  belongs_to :product
  belongs_to :user
  belongs_to :from_storage_zone, class_name: "StorageZone", optional: true
  belongs_to :to_storage_zone, class_name: "StorageZone", optional: true

  validates :movement_type, inclusion: { in: MOVEMENT_TYPES }
  validates :quantity, numericality: { greater_than: 0 }
  validate :user_can_operate_on_warehouse
  validate :zones_are_valid
  validate :sufficient_stock_for_outbound_or_transfer, if: -> { %w[outbound transfer].include?(movement_type) }

  after_create :apply_to_inventory!

  private

  def user_can_operate_on_warehouse
    return if user.blank? || warehouse.blank?
    return if user.manages_warehouse?(warehouse) && user.can_operate_stock?

    errors.add(:warehouse, "недоступен для проведения операции")
  end

  def zones_are_valid
    case movement_type
    when "inbound"
      errors.add(:to_storage_zone, "обязательна для прихода") if to_storage_zone.blank?
    when "outbound"
      errors.add(:from_storage_zone, "обязательна для расхода") if from_storage_zone.blank?
    when "transfer"
      errors.add(:from_storage_zone, "обязательна для перемещения") if from_storage_zone.blank?
      errors.add(:to_storage_zone, "обязательна для перемещения") if to_storage_zone.blank?
      if from_storage_zone.present? && to_storage_zone.present? && from_storage_zone_id == to_storage_zone_id
        errors.add(:to_storage_zone, "должна отличаться от исходной зоны")
      end
    end

    [from_storage_zone, to_storage_zone].compact.each do |zone|
      next if zone.warehouse_id == warehouse_id

      errors.add(:base, "зона #{zone.code} не принадлежит выбранному складу")
    end
  end

  def sufficient_stock_for_outbound_or_transfer
    zone = from_storage_zone || to_storage_zone
    return if zone.blank?

    inventory = Inventory.find_by(storage_zone: zone, product: product)
    current_quantity = inventory&.quantity.to_i
    return unless quantity.to_i > current_quantity

    errors.add(:quantity, "превышает доступный остаток (#{current_quantity})")
  end

  def apply_to_inventory!
    case movement_type
    when "inbound"
      adjust_inventory!(to_storage_zone, quantity)
    when "outbound"
      adjust_inventory!(from_storage_zone, -quantity)
    when "transfer"
      adjust_inventory!(from_storage_zone, -quantity)
      adjust_inventory!(to_storage_zone, quantity)
    end
  end

  def adjust_inventory!(zone, delta)
    inventory = Inventory.find_or_create_by!(warehouse:, storage_zone: zone, product:) do |record|
      record.quantity = 0
    end

    inventory.update!(quantity: inventory.quantity + delta)
  end
end
