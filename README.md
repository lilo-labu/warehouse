# Warehouse Service (Ruby on Rails)

Учебный проект по домену `warehousing`: управление складами, товарами и движением остатков.

## Реализованный функционал

- Регистрация и аутентификация пользователей через Devise.
- Авторизация через Pundit с ролями:
  - `administrator` — управление платформой, складами, пользователями и журналом.
  - `owner` — владелец складов; просмотр, аналитика, управление персоналом.
  - `manager` — оперативное управление складом, товарами, зонами и инвентаризацией.
  - `warehouse_worker` — кладовщик; просмотр товаров и проведение операций.
- Доменные сущности:
  - `Warehouse`, `StorageZone`, `Category`, `Product`, `Inventory`, `StockMovement`
  - `WarehouseAssignment`, `InventoryCheck`, `AuditLog`, `User`
- Управление пользователями: создание, роли, назначение на склады, блокировка.
- Несколько менеджеров на склад через `warehouse_assignments`.
- Зоны хранения и перемещение товаров между зонами.
- Инвентаризация со сверкой фактических остатков.
- Аналитика и экспорт CSV-отчётов (остатки, операции, инвентаризации).
- Журнал действий (audit log) по ключевым операциям.
- Пагинация Pagy (скрывается при одной странице).

## Запуск проекта

```bash
bundle install
bin/rails db:create db:migrate db:seed
bin/rails s
```

## Тесты

```bash
bin/rails test
```

## Тестовые пользователи (после `db:seed`)

| Email | Роль | Пароль |
|-------|------|--------|
| admin@warehouse.local | Администратор | password123 |
| owner@warehouse.local | Владелец | password123 |
| manager@warehouse.local | Менеджер | password123 |
| worker@warehouse.local | Кладовщик | password123 |
