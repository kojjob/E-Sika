class CartsController < ApplicationController
  before_action :set_cart

  # Display the shopping cart
  def show
    if @cart.nil?
      # Handle the case when cart is nil (no account or not created yet)
      @recommended_products = Product.active.limit(4)
      flash.now[:notice] = "Your shopping cart is empty."
    else
      # Get product IDs that are already in the cart
      cart_product_ids = @cart.line_items.pluck(:product_id)

      # Get recommended products that aren't already in the cart
      @recommended_products = if cart_product_ids.any?
        Product.active.where.not(id: cart_product_ids).limit(4)
      else
        Product.active.limit(4)
      end
    end
  end

  # Add an item to the cart
  def add
    # Ensure we have a cart
    if @cart.nil?
      redirect_to root_path, alert: "Unable to add item to cart. Please try again later."
      return
    end

    @product = Product.find(params[:product_id])

    # Find variant if specified
    variant = if params[:variant_id].present?
      @product.product_variants.find(params[:variant_id])
    else
      @product.default_variant
    end

    quantity = params[:quantity].to_i || 1

    # Check if product is already in cart
    line_item = @cart.line_items.find_by(product: @product, product_variant: variant)

    if line_item
      # Update quantity if already in cart
      line_item.update(quantity: line_item.quantity + quantity)
    else
      # Add new line item
      @cart.line_items.create!(
        product: @product,
        product_variant: variant,
        price: variant.price,
        quantity: quantity
      )
    end

    respond_to do |format|
      format.html { redirect_to cart_path, notice: "#{@product.name} added to your cart." }
      format.turbo_stream { flash.now[:notice] = "#{@product.name} added to your cart." }
      format.json { render json: { success: true, cart_count: @cart.total_items, cart_total: @cart.total } }
    end
  end

  # Remove an item from the cart
  def remove
    if @cart.nil?
      redirect_to root_path, alert: "Unable to remove item from cart. Please try again later."
      return
    end

    line_item = @cart.line_items.find(params[:line_item_id])
    product_name = line_item.product.name
    line_item.destroy

    respond_to do |format|
      format.html { redirect_to cart_path, notice: "#{product_name} removed from your cart." }
      format.turbo_stream { flash.now[:notice] = "#{product_name} removed from your cart." }
      format.json { render json: { success: true, cart_count: @cart.total_items, cart_total: @cart.total } }
    end
  end

  # Update cart item quantity
  def update_item
    if @cart.nil?
      redirect_to root_path, alert: "Unable to update cart. Please try again later."
      return
    end

    line_item = @cart.line_items.find(params[:line_item_id])
    quantity = params[:quantity].to_i

    if quantity > 0
      line_item.update(quantity: quantity)
      respond_to do |format|
        format.html { redirect_to cart_path }
        format.turbo_stream
        format.json { render json: { success: true, item_total: line_item.total, cart_total: @cart.total } }
      end
    else
      remove
    end
  end

  # Update entire cart (e.g., applying coupons)
  def update
    if @cart.nil?
      redirect_to root_path, alert: "Unable to update cart. Please try again later."
      return
    end

    if params[:coupon_code].present?
      apply_coupon(params[:coupon_code])
    end

    redirect_to cart_path
  end

  # Clear cart completely
  def destroy
    if @cart.nil?
      redirect_to root_path, alert: "No cart to clear."
      return
    end

    @cart.destroy
    session[:cart_id] = nil

    redirect_to cart_path, notice: "Your cart has been cleared."
  end

  private

  def set_cart
    @cart = current_cart
  end

  def apply_coupon(code)
    return flash[:alert] = "Unable to apply coupon." if @cart.nil?

    discount = Discount.find_by(code: code.upcase, active: true)

    if discount && @cart.valid_for_discount?(discount)
      @cart.update(discount: discount)
      flash[:notice] = "Coupon '#{code}' applied successfully!"
    else
      flash[:alert] = "Invalid coupon code."
    end
  end
end