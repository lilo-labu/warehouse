# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_07_130000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "audit_logs", force: :cascade do |t|
    t.string "action", null: false
    t.bigint "auditable_id"
    t.string "auditable_type"
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["auditable_type", "auditable_id"], name: "index_audit_logs_on_auditable"
    t.index ["auditable_type", "auditable_id"], name: "index_audit_logs_on_auditable_type_and_auditable_id"
    t.index ["created_at"], name: "index_audit_logs_on_created_at"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_categories_on_name", unique: true
  end

  create_table "inventories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "product_id", null: false
    t.integer "quantity", default: 0, null: false
    t.bigint "storage_zone_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "warehouse_id", null: false
    t.index ["product_id"], name: "index_inventories_on_product_id"
    t.index ["storage_zone_id", "product_id"], name: "index_inventories_on_storage_zone_id_and_product_id", unique: true
    t.index ["storage_zone_id"], name: "index_inventories_on_storage_zone_id"
    t.index ["warehouse_id"], name: "index_inventories_on_warehouse_id"
  end

  create_table "inventory_check_items", force: :cascade do |t|
    t.integer "actual_quantity"
    t.datetime "created_at", null: false
    t.integer "expected_quantity", default: 0, null: false
    t.bigint "inventory_check_id", null: false
    t.bigint "product_id", null: false
    t.bigint "storage_zone_id", null: false
    t.datetime "updated_at", null: false
    t.index ["inventory_check_id", "storage_zone_id", "product_id"], name: "index_inventory_check_items_unique", unique: true
    t.index ["inventory_check_id"], name: "index_inventory_check_items_on_inventory_check_id"
    t.index ["product_id"], name: "index_inventory_check_items_on_product_id"
    t.index ["storage_zone_id"], name: "index_inventory_check_items_on_storage_zone_id"
  end

  create_table "inventory_checks", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.text "notes"
    t.string "status", default: "draft", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "warehouse_id", null: false
    t.index ["user_id"], name: "index_inventory_checks_on_user_id"
    t.index ["warehouse_id"], name: "index_inventory_checks_on_warehouse_id"
  end

  create_table "products", force: :cascade do |t|
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "sku", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["sku"], name: "index_products_on_sku", unique: true
  end

  create_table "stock_movements", force: :cascade do |t|
    t.text "comment"
    t.datetime "created_at", null: false
    t.bigint "from_storage_zone_id"
    t.string "movement_type", null: false
    t.bigint "product_id", null: false
    t.integer "quantity", null: false
    t.bigint "to_storage_zone_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "warehouse_id", null: false
    t.index ["from_storage_zone_id"], name: "index_stock_movements_on_from_storage_zone_id"
    t.index ["product_id"], name: "index_stock_movements_on_product_id"
    t.index ["to_storage_zone_id"], name: "index_stock_movements_on_to_storage_zone_id"
    t.index ["user_id"], name: "index_stock_movements_on_user_id"
    t.index ["warehouse_id"], name: "index_stock_movements_on_warehouse_id"
  end

  create_table "storage_zones", force: :cascade do |t|
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.bigint "warehouse_id", null: false
    t.index ["warehouse_id", "code"], name: "index_storage_zones_on_warehouse_id_and_code", unique: true
    t.index ["warehouse_id"], name: "index_storage_zones_on_warehouse_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "blocked_at"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 3
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "warehouse_assignments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.bigint "warehouse_id", null: false
    t.index ["user_id", "warehouse_id"], name: "index_warehouse_assignments_on_user_id_and_warehouse_id", unique: true
    t.index ["user_id"], name: "index_warehouse_assignments_on_user_id"
    t.index ["warehouse_id"], name: "index_warehouse_assignments_on_warehouse_id"
  end

  create_table "warehouses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "location", null: false
    t.string "name", null: false
    t.bigint "owner_id"
    t.datetime "updated_at", null: false
    t.index ["owner_id"], name: "index_warehouses_on_owner_id"
  end

  add_foreign_key "audit_logs", "users"
  add_foreign_key "inventories", "products"
  add_foreign_key "inventories", "storage_zones"
  add_foreign_key "inventories", "warehouses"
  add_foreign_key "inventory_check_items", "inventory_checks"
  add_foreign_key "inventory_check_items", "products"
  add_foreign_key "inventory_check_items", "storage_zones"
  add_foreign_key "inventory_checks", "users"
  add_foreign_key "inventory_checks", "warehouses"
  add_foreign_key "products", "categories"
  add_foreign_key "stock_movements", "products"
  add_foreign_key "stock_movements", "storage_zones", column: "from_storage_zone_id"
  add_foreign_key "stock_movements", "storage_zones", column: "to_storage_zone_id"
  add_foreign_key "stock_movements", "users"
  add_foreign_key "stock_movements", "warehouses"
  add_foreign_key "storage_zones", "warehouses"
  add_foreign_key "warehouse_assignments", "users"
  add_foreign_key "warehouse_assignments", "warehouses"
  add_foreign_key "warehouses", "users", column: "owner_id"
end
