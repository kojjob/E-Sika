class Admin::DigitalAssetsController < Admin::BaseController
  before_action :set_product
  before_action :set_digital_asset, only: [:destroy]

  def index
    @digital_assets = @product.digital_assets
  end

  def new
    @digital_asset = @product.digital_assets.new
  end

  def create
    @digital_asset = @product.digital_assets.new(digital_asset_params)

    if params[:digital_asset][:file].present?
      if @digital_asset.save
        redirect_to admin_product_path(@product), notice: 'Digital asset was successfully added.'
      else
        render :new, status: :unprocessable_entity
      end
    else
      @digital_asset.errors.add(:file, 'must be selected')
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @digital_asset.destroy
    redirect_to admin_product_path(@product), notice: 'Digital asset was successfully removed.'
  end

  private

  def set_product
    @product = current_account.products.friendly.find(params[:product_id])
  end

  def set_digital_asset
    @digital_asset = @product.digital_assets.find(params[:id])
  end

  def digital_asset_params
    params.require(:digital_asset).permit(:name, :file, :download_limit, :days_accessible)
  end
end