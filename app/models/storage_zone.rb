class StorageZone < ApplicationRecord
  belongs_to :warehouse
  has_many :inventories, dependent: :restrict_with_error
  has_many :inventory_check_items, dependent: :restrict_with_error

  validates :name, :code, presence: true
  validates :code, uniqueness: { scope: :warehouse_id }
end
