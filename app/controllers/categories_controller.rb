class CategoriesController < ApplicationController
  include Auditable

  before_action :set_category, only: [:edit, :update, :destroy]

  def index
    authorize Category
    @pagy, @categories = pagy(policy_scope(Category).order(:name), limit: 10)
  end

  def new
    @category = Category.new
    authorize @category
  end

  def create
    @category = Category.new(category_params)
    authorize @category

    if @category.save
      log_audit("category.created", auditable: @category)
      redirect_to categories_path, notice: "Категория создана."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @category
  end

  def update
    authorize @category

    if @category.update(category_params)
      log_audit("category.updated", auditable: @category)
      redirect_to categories_path, notice: "Категория обновлена."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @category
    log_audit("category.deleted", auditable: @category)
    @category.destroy
    redirect_to categories_path, notice: "Категория удалена."
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name)
  end
end
