class Admin::ProductVariantsController < Admin::BaseController
  before_action :set_product
  before_action :set_product_variant, only: [:show, :edit, :update, :destroy]

  def index
    @product_variants = @product.product_variants
  end

  def show
  end

  def new
    @product_variant = @product.product_variants.new
  end

  def create
    @product_variant = @product.product_variants.new(product_variant_params)

    if @product_variant.save
      redirect_to admin_product_path(@product), notice: 'Variant was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product_variant.update(product_variant_params)
      redirect_to admin_product_path(@product), notice: 'Variant was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product_variant.destroy
    redirect_to admin_product_path(@product), notice: 'Variant was successfully deleted.'
  end

  private

  def set_product
    @product = current_account.products.friendly.find(params[:product_id])
  end

  def set_product_variant
    @product_variant = @product.product_variants.find(params[:id])
  end

  def product_variant_params
    params.require(:product_variant).permit(
      :name, :price, :compare_at_price, :sku, :barcode,
      :weight, :taxable, :inventory_quantity, :requires_shipping,
      :option1, :option2, :option3, :option1_value, :option2_value, :option3_value
    )
  end
end