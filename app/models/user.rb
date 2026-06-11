class User < ApplicationRecord
  ROLE_LABELS = {
    "administrator" => "Администратор",
    "owner" => "Владелец",
    "manager" => "Менеджер",
    "warehouse_worker" => "Кладовщик"
  }.freeze

  MANAGEABLE_ROLES_BY_OWNER = %w[manager warehouse_worker].freeze

  enum :role, { administrator: 0, owner: 1, manager: 2, warehouse_worker: 3 }

  has_many :warehouse_assignments, dependent: :destroy
  has_many :assigned_warehouses, through: :warehouse_assignments, source: :warehouse
  has_many :owned_warehouses, class_name: "Warehouse", foreign_key: :owner_id, dependent: :nullify, inverse_of: :owner
  has_many :stock_movements, dependent: :nullify
  has_many :inventory_checks, dependent: :nullify
  has_many :audit_logs, dependent: :nullify

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  validates :role, presence: true
  validate :warehouse_worker_has_single_assignment, if: :warehouse_worker?

  alias_method :admin?, :administrator?

  def role_label
    ROLE_LABELS.fetch(role, role)
  end

  def blocked?
    blocked_at.present?
  end

  def active_for_authentication?
    super && !blocked?
  end

  def inactive_message
    blocked? ? :blocked : super
  end

  def accessible_warehouse_ids
    case role
    when "administrator"
      Warehouse.pluck(:id)
    when "owner"
      owned_warehouses.pluck(:id)
    when "manager", "warehouse_worker"
      assigned_warehouses.pluck(:id)
    else
      []
    end
  end

  def can_operate_stock?
    manager? || warehouse_worker?
  end

  def can_view_analytics?
    administrator? || owner? || manager?
  end

  def manages_warehouse?(warehouse_record)
    return true if administrator?
    return owned_warehouses.exists?(id: warehouse_record.id) if owner?
    return assigned_warehouses.exists?(id: warehouse_record.id) if manager? || warehouse_worker?

    false
  end

  def manages_user?(other_user)
    return false if other_user == self
    return true if administrator?

    return false unless owner?
    return false unless MANAGEABLE_ROLES_BY_OWNER.include?(other_user.role)

    other_user.assigned_warehouses.exists?(id: owned_warehouses.select(:id))
  end

  def assignable_warehouse_ids_for(actor)
    return Warehouse.pluck(:id) if actor.administrator?
    return actor.owned_warehouses.pluck(:id) if actor.owner?

    []
  end

  private

  def warehouse_worker_has_single_assignment
    return if warehouse_assignments.empty?
    return if warehouse_assignments.size <= 1

    errors.add(:base, "кладовщик может быть закреплён только за одним складом")
  end
end
