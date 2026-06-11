class AuditLog < ApplicationRecord
  ACTION_LABELS = {
    "user.created" => "Создан пользователь",
    "user.updated" => "Обновлён пользователь",
    "user.blocked" => "Пользователь заблокирован",
    "user.unblocked" => "Пользователь разблокирован",
    "warehouse.created" => "Создан склад",
    "warehouse.updated" => "Обновлён склад",
    "warehouse.deleted" => "Удалён склад",
    "product.created" => "Создан товар",
    "product.updated" => "Обновлён товар",
    "product.deleted" => "Удалён товар",
    "category.created" => "Создана категория",
    "category.updated" => "Обновлена категория",
    "category.deleted" => "Удалена категория",
    "stock_movement.created" => "Проведена операция",
    "storage_zone.created" => "Создана зона хранения",
    "storage_zone.updated" => "Обновлена зона хранения",
    "storage_zone.deleted" => "Удалена зона хранения",
    "inventory_check.created" => "Начата инвентаризация",
    "inventory_check.completed" => "Завершена инвентаризация",
    "assignment.created" => "Назначение на склад",
    "assignment.deleted" => "Снято назначение со склада",
    "report.exported" => "Экспорт отчёта"
  }.freeze

  belongs_to :user, optional: true
  belongs_to :auditable, polymorphic: true, optional: true

  validates :action, presence: true

  scope :recent, -> { order(created_at: :desc) }

  def action_label
    ACTION_LABELS.fetch(action, action)
  end
end
