class InventoryCheck < ApplicationRecord
  STATUSES = %w[draft completed].freeze

  belongs_to :warehouse
  belongs_to :user
  has_many :inventory_check_items, dependent: :destroy

  accepts_nested_attributes_for :inventory_check_items

  validates :status, inclusion: { in: STATUSES }

  scope :recent, -> { order(created_at: :desc) }

  def draft?
    status == "draft"
  end

  def completed?
    status == "completed"
  end

  def complete!(actor:)
    return false unless draft?

    transaction do
      inventory_check_items.find_each do |item|
        next if item.actual_quantity.nil?

        difference = item.actual_quantity - item.expected_quantity
        next if difference.zero?

        inventory = Inventory.find_or_create_by!(
          warehouse: warehouse,
          storage_zone: item.storage_zone,
          product: item.product
        ) { |record| record.quantity = 0 }

        inventory.update!(quantity: item.actual_quantity)
      end

      update!(status: "completed", completed_at: Time.current)
      AuditLogger.log(
        user: actor,
        action: "inventory_check.completed",
        auditable: self,
        metadata: { warehouse_id: warehouse_id, items_count: inventory_check_items.count }
      )
    end

    true
  end
end
