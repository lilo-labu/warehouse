require "test_helper"

class StockMovementTest < ActiveSupport::TestCase
  setup do
    @warehouse = Warehouse.create!(name: "Main Warehouse", location: "Moscow")
    @zone = @warehouse.storage_zones.find_by!(code: "MAIN")
    @user = User.create!(email: "manager@example.com", password: "password123", role: :manager)
    WarehouseAssignment.create!(user: @user, warehouse: @warehouse)
    @category = Category.create!(name: "Electronics")
    @product = Product.create!(name: "Scanner", sku: "SCN-001", category: @category)
  end

  test "inbound increases inventory quantity" do
    StockMovement.create!(
      user: @user,
      warehouse: @warehouse,
      product: @product,
      movement_type: "inbound",
      quantity: 10,
      to_storage_zone: @zone
    )

    inventory = Inventory.find_by!(storage_zone: @zone, product: @product)
    assert_equal 10, inventory.quantity
  end

  test "outbound validates available stock" do
    StockMovement.create!(
      user: @user,
      warehouse: @warehouse,
      product: @product,
      movement_type: "inbound",
      quantity: 5,
      to_storage_zone: @zone
    )

    movement = StockMovement.new(
      user: @user,
      warehouse: @warehouse,
      product: @product,
      movement_type: "outbound",
      quantity: 8,
      from_storage_zone: @zone
    )

    assert_not movement.valid?
    assert_includes movement.errors[:quantity].first, "превышает доступный остаток"
  end

  test "transfer moves stock between zones" do
    second_zone = @warehouse.storage_zones.create!(name: "Reserve", code: "RES")
    StockMovement.create!(
      user: @user,
      warehouse: @warehouse,
      product: @product,
      movement_type: "inbound",
      quantity: 10,
      to_storage_zone: @zone
    )

    StockMovement.create!(
      user: @user,
      warehouse: @warehouse,
      product: @product,
      movement_type: "transfer",
      quantity: 4,
      from_storage_zone: @zone,
      to_storage_zone: second_zone
    )

    assert_equal 6, Inventory.find_by!(storage_zone: @zone, product: @product).quantity
    assert_equal 4, Inventory.find_by!(storage_zone: second_zone, product: @product).quantity
  end
end
