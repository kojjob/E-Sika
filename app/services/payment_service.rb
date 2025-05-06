class PaymentService
  def initialize(account, order, options = {})
    @account = account
    @order = order
    @options = options
    @payment_provider = find_payment_provider
  end
  
  def process_payment(payment_method_id = nil)
    return { success: false, error: 'No payment provider configured' } unless @payment_provider
    
    case @payment_provider.provider_type
    when 'stripe'
      process_stripe_payment(payment_method_id)
    when 'paypal'
      process_paypal_payment
    when 'manual'
      process_manual_payment
    else
      { success: false, error: 'Unsupported payment provider' }
    end
  end
  
  private
  
  def find_payment_provider
    provider_id = @options[:payment_provider_id]
    
    if provider_id
      @account.payment_providers.find_by(id: provider_id)
    else
      @account.payment_providers.where(active: true).first
    end
  end
  
  def process_stripe_payment(payment_method_id)
    return { success: false, error: 'Stripe payment method ID is required' } unless payment_method_id
    
    begin
      # Initialize Stripe with the account's API key
      Stripe.api_key = @payment_provider.credentials_for('secret_key')
      
      # Create a payment intent
      payment_intent = Stripe::PaymentIntent.create(
        amount: (@order.total_price * 100).to_i, # Amount in cents
        currency: @order.currency.downcase,
        payment_method: payment_method_id,
        confirmation_method: 'manual',
        confirm: true,
        description: "Order #{@order.order_number}",
        metadata: {
          order_id: @order.id,
          order_number: @order.order_number
        }
      )
      
      # Process the payment result
      if payment_intent.status == 'succeeded'
        @order.update(
          status: 'paid',
          financial_status: 'paid',
          payment_gateway: 'stripe',
          payment_method: 'credit_card'
        )
        
        { success: true, payment_intent: payment_intent }
      else
        { success: false, error: 'Payment processing failed', payment_intent: payment_intent }
      end
    rescue Stripe::CardError => e
      { success: false, error: e.message }
    rescue Stripe::StripeError => e
      { success: false, error: e.message }
    rescue => e
      { success: false, error: "An unexpected error occurred: #{e.message}" }
    end
  end
  
  def process_paypal_payment
    # This would contain the PayPal integration logic
    # For now, we'll just return a placeholder response
    { success: false, error: 'PayPal integration not implemented yet' }
  end
  
  def process_manual_payment
    # Mark the order as pending payment
    @order.update(
      status: 'pending',
      financial_status: 'pending',
      payment_gateway: 'manual',
      payment_method: @options[:payment_method] || 'manual'
    )
    
    { success: true, message: 'Manual payment recorded' }
  end
end