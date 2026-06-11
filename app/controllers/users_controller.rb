class UsersController < ApplicationController
  include Auditable

  before_action :set_user, only: [:edit, :update, :block, :unblock]
  before_action :enforce_owner_role_limits, only: [:create, :update]

  def index
    authorize User
    @pagy, @users = pagy(policy_scope(User), limit: 15)
  end

  def new
    @user = User.new
    authorize @user
    load_form_dependencies
  end

  def create
    @user = User.new
    authorize @user

    if save_user_with_assignments
      log_audit("user.created", auditable: @user, metadata: { email: @user.email, role: @user.role })
      redirect_to users_path, notice: "Пользователь создан."
    else
      load_form_dependencies
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @user
    load_form_dependencies
  end

  def update
    authorize @user

    if save_user_with_assignments
      log_audit("user.updated", auditable: @user, metadata: { email: @user.email, role: @user.role })
      redirect_to users_path, notice: "Пользователь обновлён."
    else
      load_form_dependencies
      render :edit, status: :unprocessable_entity
    end
  end

  def block
    authorize @user, :block?

    @user.update!(blocked_at: Time.current)
    log_audit("user.blocked", auditable: @user, metadata: { email: @user.email })
    redirect_to users_path, notice: "Пользователь заблокирован."
  end

  def unblock
    authorize @user, :unblock?

    @user.update!(blocked_at: nil)
    log_audit("user.unblocked", auditable: @user, metadata: { email: @user.email })
    redirect_to users_path, notice: "Пользователь разблокирован."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    permitted = [:email, :password, :password_confirmation, :role]
    permitted << { warehouse_ids: [] } if current_user.administrator? || current_user.owner?
    params.require(:user).permit(permitted)
  end

  def save_user_with_assignments
    attrs = user_params.except(:warehouse_ids)
    attrs.delete(:password) if attrs[:password].blank?
    attrs.delete(:password_confirmation) if attrs[:password_confirmation].blank?

    success = false
    User.transaction do
      @user.assign_attributes(attrs)
      success = @user.save
      raise ActiveRecord::Rollback unless success

      sync_assignments! if assignable_role?
    end
    success
  end

  def sync_assignments!
    warehouse_ids = Array(user_params[:warehouse_ids]).reject(&:blank?).map(&:to_i)
    allowed_ids = @user.assignable_warehouse_ids_for(current_user) & warehouse_ids

    if @user.warehouse_worker? && allowed_ids.size > 1
      @user.errors.add(:base, "кладовщик может быть закреплён только за одним складом")
      raise ActiveRecord::Rollback
    end

    @user.warehouse_assignments.where.not(warehouse_id: allowed_ids).destroy_all
    allowed_ids.each do |warehouse_id|
      @user.warehouse_assignments.find_or_create_by!(warehouse_id: warehouse_id)
    end
  end

  def assignable_role?
    @user.manager? || @user.warehouse_worker?
  end

  def enforce_owner_role_limits
    return unless current_user.owner?

    role = params.dig(:user, :role)
    return if role.blank?
    return if User::MANAGEABLE_ROLES_BY_OWNER.include?(role)

    redirect_to users_path, alert: "Владелец может назначать только менеджеров и кладовщиков."
  end

  def load_form_dependencies
    @warehouses = if current_user.administrator?
                    Warehouse.order(:name)
                  else
                    current_user.owned_warehouses.order(:name)
                  end
    @roles = if current_user.administrator?
               User::ROLE_LABELS
             else
               User::ROLE_LABELS.slice("manager", "warehouse_worker")
             end
  end
end
