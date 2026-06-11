class WarehouseAssignmentsController < ApplicationController
  include Auditable

  before_action :set_warehouse
  before_action :set_assignment, only: [:destroy]

  def index
    authorize @warehouse, :manage_staff?
    @assignments = @warehouse.warehouse_assignments.includes(:user).order("users.email")
    @available_managers = User.manager.where.not(id: @warehouse.assigned_users.select(:id)).order(:email)
    @available_workers = User.warehouse_worker.where.not(id: @warehouse.assigned_users.select(:id)).order(:email)
  end

  def create
    authorize @warehouse, :manage_staff?

    user = User.find(params[:user_id])
    assignment = @warehouse.warehouse_assignments.build(user: user)

    if user.warehouse_worker? && user.warehouse_assignments.exists?
      redirect_to warehouse_warehouse_assignments_path(@warehouse), alert: "Кладовщик уже закреплён за другим складом."
      return
    end

    if assignment.save
      log_audit("assignment.created", auditable: assignment, metadata: { warehouse_id: @warehouse.id, user_id: user.id })
      redirect_to warehouse_warehouse_assignments_path(@warehouse), notice: "Пользователь назначен на склад."
    else
      redirect_to warehouse_warehouse_assignments_path(@warehouse), alert: assignment.errors.full_messages.to_sentence
    end
  end

  def destroy
    authorize @warehouse, :manage_staff?

    @assignment.destroy
    log_audit("assignment.deleted", auditable: @assignment, metadata: { warehouse_id: @warehouse.id, user_id: @assignment.user_id })
    redirect_to warehouse_warehouse_assignments_path(@warehouse), notice: "Назначение снято."
  end

  private

  def set_warehouse
    @warehouse = Warehouse.find(params[:warehouse_id])
  end

  def set_assignment
    @assignment = @warehouse.warehouse_assignments.find(params[:id])
  end
end
