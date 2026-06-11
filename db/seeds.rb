def seed_user(email:, role:, password: "password123")
  user = User.find_or_initialize_by(email: email)
  user.password = password if user.new_record?
  user.role = role
  user.blocked_at = nil
  user.save!
  user
end

def assign_warehouses(user, warehouses)
  Array(warehouses).each do |warehouse|
    WarehouseAssignment.find_or_create_by!(user: user, warehouse: warehouse)
  end
end

administrator = seed_user(email: "admin@warehouse.local", role: :administrator)
owner = seed_user(email: "owner@warehouse.local", role: :owner)

category = Category.find_or_create_by!(name: "General")
warehouse = Warehouse.find_or_create_by!(name: "Main Warehouse", location: "Moscow")
warehouse.update!(owner: owner)

manager = seed_user(email: "manager@warehouse.local", role: :manager)
worker = seed_user(email: "worker@warehouse.local", role: :warehouse_worker)
assign_warehouses(manager, warehouse)
assign_warehouses(worker, warehouse)

zone = warehouse.storage_zones.find_by!(code: "MAIN")
product = Product.find_or_create_by!(sku: "SKU-001") do |record|
  record.name = "Sample Item"
  record.category = category
end

unless StockMovement.exists?(warehouse:, product:, movement_type: "inbound", quantity: 50)
  StockMovement.create!(
    warehouse: warehouse,
    product: product,
    user: manager,
    movement_type: "inbound",
    quantity: 50,
    to_storage_zone: zone,
    comment: "Initial load from seeds"
  )
end

puts "Seed completed."
puts "  Administrator: #{administrator.email}"
puts "  Owner: #{owner.email}"
puts "  Manager: #{manager.email}"
puts "  Worker: #{worker.email}"
puts "  Password for all: password123"
