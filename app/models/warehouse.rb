class Warehouse < ApplicationRecord
  belongs_to :owner, class_name: "User", optional: true, inverse_of: :owned_warehouses
  has_many :warehouse_assignments, dependent: :destroy
  has_many :assigned_users, through: :warehouse_assignments, source: :user
  has_many :managers, -> { where(role: User.roles[:manager]) }, through: :warehouse_assignments, source: :user
  has_many :workers, -> { where(role: User.roles[:warehouse_worker]) }, through: :warehouse_assignments, source: :user
  has_many :storage_zones, dependent: :destroy
  has_many :inventories, dependent: :destroy
  has_many :products, through: :inventories
  has_many :stock_movements, dependent: :restrict_with_error
  has_many :inventory_checks, dependent: :destroy

  validates :name, :location, presence: true
  validate :owner_must_be_owner_role

  after_create :create_default_storage_zone

  private

  def owner_must_be_owner_role
    return if owner.blank?
    return if owner.owner?

    errors.add(:owner, "должен иметь роль владельца склада")
  end

  def create_default_storage_zone
    storage_zones.find_or_create_by!(code: "MAIN") do |zone|
      zone.name = "Основная зона"
      zone.description = "Зона по умолчанию"
    end
  end
end
