class UpdateRolesAndWarehouseAssignments < ActiveRecord::Migration[8.1]
  def up
    add_reference :warehouses, :owner, foreign_key: { to_table: :users }, null: true
    add_reference :users, :warehouse, foreign_key: true, null: true

    execute "UPDATE users SET role = 0 WHERE role = 3"
    execute "UPDATE users SET role = 3 WHERE role = 1"

    change_column_default :users, :role, from: 1, to: 3
  end

  def down
    change_column_default :users, :role, from: 3, to: 1

    execute "UPDATE users SET role = 1 WHERE role = 3"
    execute "UPDATE users SET role = 3 WHERE role = 0"

    remove_reference :users, :warehouse, foreign_key: true
    remove_reference :warehouses, :owner, foreign_key: { to_table: :users }
  end
end
