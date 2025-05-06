class Admin::ProductCategoriesController < Admin::BaseController
  before_action :set_product_category, only: [:show, :edit, :update, :destroy]

  def index
    @pagy, @product_categories = pagy(current_account.product_categories.sorted, items: 20)
  end

  def show
  end

  def new
    @product_category = current_account.product_categories.new
  end

  def create
    @product_category = current_account.product_categories.new(product_category_params)

    if @product_category.save
      redirect_to admin_product_categories_path, notice: 'Category was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product_category.update(product_category_params)
      redirect_to admin_product_categories_path, notice: 'Category was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product_category.destroy
    redirect_to admin_product_categories_path, notice: 'Category was successfully deleted.'
  end

  private

  def set_product_category
    @product_category = current_account.product_categories.find(params[:id])
  end

  def product_category_params
    params.require(:product_category).permit(:name, :description, :position)
  end
end