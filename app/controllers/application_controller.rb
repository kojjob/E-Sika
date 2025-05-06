class ApplicationController < ActionController::Base
  # Include Pagy for pagination
  include Pagy::Backend

  # Set default meta tags
  before_action :set_default_meta_tags

  # Add HTTP/2 server push for critical assets in production
  before_action :push_critical_assets, if: -> { Rails.env.production? }

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # Using a simpler configuration to avoid callback action errors
  allow_browser versions: :modern, redirect: false

  # Devise configuration
  before_action :configure_permitted_parameters, if: :devise_controller?

  # Authentication helpers
  helper_method :current_user, :user_signed_in?, :current_account, :current_customer, :current_cart

  # Set up acts_as_tenant for multi-tenancy
  set_current_tenant_through_filter
  before_action :set_current_account

  # Legacy user authentication (will be phased out)
  def current_user
    return @current_user if defined?(@current_user)

    if account_signed_in?
      # If using account authentication, create a virtual user from the account
      account = current_account_from_devise
      if account
        user = User.find_by(email: account.email)
        if user.nil?
          # Create a virtual user object (not saved to database)
          user = User.new(email: account.email)
          user.id = account.id # Use the account ID as the user ID
        end
        @current_user = user
      end
    else
      # Legacy user authentication
      @current_user = User.find_by(id: session[:user_id]) if session[:user_id]
    end

    @current_user
  end

  def user_signed_in?
    account_signed_in? || session[:user_id].present?
  end

  # Check if an account is signed in using Devise
  def account_signed_in?
    # Use warden directly to avoid recursion
    warden.authenticate?(scope: :account)
  end

  # Account is now the primary authentication model
  def current_account
    return @current_account if defined?(@current_account)

    if account_signed_in?
      # If using Devise account authentication
      @current_account = current_account_from_devise
    elsif user_signed_in?
      # Legacy: If using user authentication
      @current_account = if session[:current_account_id]
                         Account.find_by(id: session[:current_account_id])
                       end

      # Fall back to the first account if current account not set or invalid
      @current_account ||= current_user.accounts.first if current_user.accounts.any?
    end

    @current_account
  end

  private

  def push_critical_assets
    # Use the helper method to add HTTP/2 server push headers
    http2_push_critical_assets if respond_to?(:http2_push_critical_assets)
  end

  def current_account_from_devise
    # This is provided by Devise
    # Use warden to get the account directly to avoid infinite recursion
    warden.authenticate(scope: :account)
  end

  def set_current_account
    ActsAsTenant.current_tenant = current_account if current_account
  end

  def authenticate_user!
    unless user_signed_in?
      authenticate_account!
    end
  end

  def authenticate_account!
    unless account_signed_in?
      redirect_to new_account_session_path, alert: "You need to sign in or sign up before continuing."
    end
  end

  def require_account!
    unless current_account
      redirect_to new_account_path, alert: "You need to create a store before continuing."
    end
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :subdomain, :domain])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name, :subdomain, :domain])
  end

  def set_default_meta_tags
    # Set default meta tags using our helper method
    @page_title = 'Multi-selling E-commerce Platform'
    @page_description = 'E-Sika is a sophisticated e-commerce platform supporting physical products, digital downloads, services, and affiliate marketing.'
    @page_keywords = 'e-commerce, online store, digital products, services, affiliate marketing'

    # Set store-specific meta tags if in store context
    if current_account
      @page_title = current_account.name
      @page_description = "Shop at #{current_account.name} for quality products and services."
    end
  end

  # Get the current customer from session or cookies
  def current_customer
    return @current_customer if defined?(@current_customer)

    @current_customer = if session[:customer_id]
      Customer.find_by(id: session[:customer_id])
    elsif cookies.signed[:customer_token].present?
      Customer.find_by(authentication_token: cookies.signed[:customer_token])
    end
  end

  # Get the current cart or create a new one
  def current_cart
    return @current_cart if defined?(@current_cart)

    # Try to find an existing cart
    @current_cart = if session[:cart_id]
      Cart.find_by(id: session[:cart_id])
    end

    # Return nil if no current_account (prevents errors when account not set)
    return nil unless current_account

    # If no cart exists or it belongs to a different account, create a new one
    if @current_cart.nil? || @current_cart.account_id != current_account.id
      cart_params = {
        account: current_account,
        session_id: session.id
      }

      # Only add customer if present
      cart_params[:customer] = current_customer if current_customer

      @current_cart = Cart.create(cart_params)
      session[:cart_id] = @current_cart.id
    end

    # Associate cart with customer if logged in and not already associated
    if current_customer && @current_cart.customer_id != current_customer.id
      @current_cart.update(customer: current_customer)
    end

    @current_cart
  end
end
