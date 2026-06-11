class AddExtendedWarehouseFeatures < ActiveRecord::Migration[8.1]
  class MigrationUser < ApplicationRecord
    self.table_name = "users"
  end

  class MigrationWarehouse < ApplicationRecord
    self.table_name = "warehouses"
  end

  class MigrationInventory < ApplicationRecord
    self.table_name = "inventories"
  end

  class MigrationWarehouseAssignment < ApplicationRecord
    self.table_name = "warehouse_assignments"
  end

  class MigrationStorageZone < ApplicationRecord
    self.table_name = "storage_zones"
  end

  def up
    add_column :users, :blocked_at, :datetime

    create_table :warehouse_assignments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :warehouse, null: false, foreign_key: true
      t.timestamps
    end
    add_index :warehouse_assignments, [:user_id, :warehouse_id], unique: true

    MigrationUser.where.not(warehouse_id: nil).find_each do |user|
      MigrationWarehouseAssignment.find_or_create_by!(user_id: user.id, warehouse_id: user.warehouse_id)
    end

    remove_reference :users, :warehouse, foreign_key: true

    create_table :storage_zones do |t|
      t.references :warehouse, null: false, foreign_key: true
      t.string :name, null: false
      t.string :code, null: false
      t.text :description
      t.timestamps
    end
    add_index :storage_zones, [:warehouse_id, :code], unique: true

    MigrationWarehouse.find_each do |warehouse|
      MigrationStorageZone.create!(
        warehouse_id: warehouse.id,
        name: "Основная зона",
        code: "MAIN",
        description: "Зона по умолчанию"
      )
    end

    add_reference :inventories, :storage_zone, foreign_key: true

    MigrationInventory.find_each do |inventory|
      zone = MigrationStorageZone.find_by!(warehouse_id: inventory.warehouse_id, code: "MAIN")
      inventory.update_column(:storage_zone_id, zone.id)
    end

    change_column_null :inventories, :storage_zone_id, false
    remove_index :inventories, name: "index_inventories_on_warehouse_id_and_product_id"
    add_index :inventories, [:storage_zone_id, :product_id], unique: true

    add_reference :stock_movements, :from_storage_zone, foreign_key: { to_table: :storage_zones }
    add_reference :stock_movements, :to_storage_zone, foreign_key: { to_table: :storage_zones }

    create_table :inventory_checks do |t|
      t.references :warehouse, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :status, null: false, default: "draft"
      t.text :notes
      t.datetime :completed_at
      t.timestamps
    end

    create_table :inventory_check_items do |t|
      t.references :inventory_check, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :storage_zone, null: false, foreign_key: true
      t.integer :expected_quantity, null: false, default: 0
      t.integer :actual_quantity
      t.timestamps
    end
    add_index :inventory_check_items,
              [:inventory_check_id, :storage_zone_id, :product_id],
              unique: true,
              name: "index_inventory_check_items_unique"

    create_table :audit_logs do |t|
      t.references :user, foreign_key: true
      t.string :action, null: false
      t.references :auditable, polymorphic: true
      t.jsonb :metadata, null: false, default: {}
      t.string :ip_address
      t.timestamps
    end
    add_index :audit_logs, :created_at
    add_index :audit_logs, [:auditable_type, :auditable_id]
  end

  def down
    add_reference :users, :warehouse, foreign_key: true

    MigrationWarehouseAssignment.find_each do |assignment|
      user = MigrationUser.find(assignment.user_id)
      next if user.warehouse_id.present?

      user.update_column(:warehouse_id, assignment.warehouse_id)
    end

    drop_table :audit_logs
    drop_table :inventory_check_items
    drop_table :inventory_checks

    remove_reference :stock_movements, :from_storage_zone, foreign_key: { to_table: :storage_zones }
    remove_reference :stock_movements, :to_storage_zone, foreign_key: { to_table: :storage_zones }

    remove_index :inventories, column: [:storage_zone_id, :product_id]
    add_index :inventories, [:warehouse_id, :product_id], unique: true

    remove_reference :inventories, :storage_zone, foreign_key: true
    drop_table :storage_zones
    drop_table :warehouse_assignments
    remove_column :users, :blocked_at
  end
end
