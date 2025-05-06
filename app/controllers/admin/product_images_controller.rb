class Admin::ProductImagesController < Admin::BaseController
  before_action :set_product
  before_action :set_product_image, only: [:destroy, :reorder]

  def index
    @product_images = @product.product_images
  end

  def new
    @product_image = @product.product_images.new
  end

  def create
    @product_image = @product.product_images.new(account: current_account)

    if params[:product_image][:image].present?
      if @product_image.save
        begin
          @product_image.image.attach(params[:product_image][:image])
          redirect_to admin_product_path(@product), notice: 'Image was successfully added.'
        rescue => e
          # If there's an error attaching the image, destroy the product_image record
          @product_image.destroy
          @product_image.errors.add(:image, "could not be attached: #{e.message}")
          render :new, status: :unprocessable_entity
        end
      else
        render :new, status: :unprocessable_entity
      end
    else
      @product_image.errors.add(:image, 'must be selected')
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @product_image.destroy
    redirect_to admin_product_path(@product), notice: 'Image was successfully removed.'
  end

  def reorder
    new_position = params[:position].to_i
    old_position = @product_image.position

    if new_position != old_position
      ActiveRecord::Base.transaction do
        if new_position < old_position
          # Moving up: increment positions of images in between
          @product.product_images.where(position: new_position...old_position).update_all('position = position + 1')
        else
          # Moving down: decrement positions of images in between
          @product.product_images.where(position: (old_position + 1)..new_position).update_all('position = position - 1')
        end
        @product_image.update(position: new_position)
      end
    end

    respond_to do |format|
      format.json { render json: { success: true } }
    end
  end

  private

  def set_product
    @product = current_account.products.friendly.find(params[:product_id])
  end

  def set_product_image
    @product_image = @product.product_images.find(params[:id])
  end
end