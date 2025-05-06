class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: [:show, :edit, :update, :destroy, :toggle_status]

  def index
    @pagy, @products = pagy(current_account.products.order(created_at: :desc), items: 20)
  end

  def show
  end

  def new
    @product = current_account.products.new
  end

  def create
    @product = current_account.products.new(product_params)

    if @product.save
      redirect_to admin_product_path(@product), notice: 'Product was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    # Make sure @product is properly set by the before_action
    # This is just to ensure the edit view has the product data
    @product = current_account.products.friendly.find(params[:id]) if @product.nil?
  end

  def update
    if @product.update(product_params)
      redirect_to admin_product_path(@product), notice: 'Product was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy
    redirect_to admin_products_path, notice: 'Product was successfully deleted.'
  end

  def toggle_status
    new_status = @product.active? ? 'archived' : 'active'
    if @product.update(status: new_status)
      redirect_to admin_product_path(@product), notice: "Product was successfully #{new_status}."
    else
      redirect_to admin_product_path(@product), alert: 'There was a problem updating the product status.'
    end
  end

  private

  def set_product
    @product = current_account.products.friendly.find(params[:id])

    # If an old slug or a numeric id was used to find the record, redirect to the new path
    if request.path != admin_product_path(@product)
      redirect_to admin_product_path(@product), status: :moved_permanently
    end
  end

  def product_params
    params.require(:product).permit(
      :name, :description, :price, :compare_at_price, :product_type,
      :sku, :barcode, :status, :taxable, :weight, :weight_unit,
      :meta_title, :meta_description, :meta_keywords, :slug,
      product_category_ids: []
    )
  end
end