class CheckoutController < ApplicationController
  before_action :set_order, only: [:show, :payment, :process_payment, :complete]
  before_action :set_account
  
  def show
    # Checkout summary page
    @shipping_methods = available_shipping_methods
  end
  
  def payment
    # Payment page
    @payment_providers = @account.payment_providers.where(active: true)
    @stripe_public_key = stripe_provider&.credentials_for('public_key')
  end
  
  def process_payment
    payment_service = PaymentService.new(@account, @order, payment_params)
    result = payment_service.process_payment(params[:payment_method_id])
    
    if result[:success]
      redirect_to complete_checkout_path(@order)
    else
      @error = result[:error]
      render :payment
    end
  end
  
  def complete
    # Order confirmation page
  end
  
  private
  
  def set_order
    @order = Order.find_by(id: params[:id])
    redirect_to root_path, alert: "Order not found" unless @order
  end
  
  def set_account
    @account = @order&.account || Account.find_by(subdomain: request.subdomain)
    redirect_to root_path, alert: "Store not found" unless @account
  end
  
  def payment_params
    params.permit(:payment_provider_id, :payment_method)
  end
  
  def stripe_provider
    @account.payment_providers.find_by(provider_type: 'stripe', active: true)
  end
  
  def available_shipping_methods
    # Find applicable shipping rates based on the customer's address
    country = @order.shipping_address&.dig('country')
    region = @order.shipping_address&.dig('province')
    subtotal = @order.subtotal_price
    
    return [] unless country && subtotal
    
    zones = @account.shipping_zones.select do |zone|
      zone.covers_country?(country) && 
      (region.blank? || zone.covers_region?(country, region))
    end
    
    rates = []
    zones.each do |zone|
      zone.shipping_rates.each do |rate|
        rates << rate if rate.applicable_for_order?(subtotal)
      end
    end
    
    rates
  end
end