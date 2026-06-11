require "test_helper"

class AuthorizationTest < ActionDispatch::IntegrationTest
  setup do
    @owner = User.create!(email: "owner@example.com", password: "password123", role: :owner)
    @warehouse = Warehouse.create!(name: "Test Warehouse", location: "SPB", owner: @owner)
    @manager = User.create!(email: "manager@example.com", password: "password123", role: :manager)
    @worker = User.create!(email: "worker@example.com", password: "password123", role: :warehouse_worker)
    WarehouseAssignment.create!(user: @manager, warehouse: @warehouse)
    WarehouseAssignment.create!(user: @worker, warehouse: @warehouse)
    @administrator = User.create!(email: "admin@example.com", password: "password123", role: :administrator)
  end

  test "warehouse worker can access new stock movement page" do
    sign_in @worker

    get new_stock_movement_path

    assert_response :success
  end

  test "administrator cannot access new stock movement page" do
    sign_in @administrator

    get new_stock_movement_path

    assert_redirected_to root_path
  end

  test "owner cannot access new stock movement page" do
    sign_in @owner

    get new_stock_movement_path

    assert_redirected_to root_path
  end

  test "owner can view assigned warehouse" do
    sign_in @owner

    get warehouse_path(@warehouse)

    assert_response :success
  end

  test "administrator can create warehouse" do
    sign_in @administrator

    assert_difference("Warehouse.count", 1) do
      post warehouses_path, params: { warehouse: { name: "North Hub", location: "Kazan" } }
    end
  end

  test "manager cannot create warehouse" do
    sign_in @manager

    assert_no_difference("Warehouse.count") do
      post warehouses_path, params: { warehouse: { name: "South Hub", location: "Sochi" } }
    end

    assert_redirected_to root_path
  end

  test "administrator can access users index" do
    sign_in @administrator

    get users_path

    assert_response :success
  end

  test "warehouse worker cannot access analytics" do
    sign_in @worker

    get analytics_path

    assert_redirected_to root_path
  end
end
