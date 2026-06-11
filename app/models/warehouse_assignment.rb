class WarehouseAssignment < ApplicationRecord
  belongs_to :user
  belongs_to :warehouse

  validates :warehouse_id, uniqueness: { scope: :user_id }
  validate :user_role_allows_assignment
  validate :owner_controls_warehouse, if: -> { user&.owner? == false && assigned_by_owner_context? }

  private

  def user_role_allows_assignment
    return if user.blank?
    return if user.manager? || user.warehouse_worker?

    errors.add(:user, "может быть назначен только менеджеру или кладовщику")
  end

  def assigned_by_owner_context?
    false
  end
end
