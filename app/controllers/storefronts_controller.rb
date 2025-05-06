class StorefrontsController < ApplicationController
  layout 'storefront'
  def show
    subdomain = params[:subdomain]
    @account = Account.find_by(subdomain: subdomain)

    # In development mode, if no account is found with the given subdomain,
    # use the first active account for demonstration purposes
    if Rails.env.development? && @account.nil?
      @account = Account.where(active: true).first

      if @account.nil?
        redirect_to root_path, alert: "No active stores found. Please create an account with an active store."
        return
      end
    elsif !@account&.active?
      redirect_to root_path, alert: "Store not found"
      return
    end

    @storefront = @account.storefronts.first
    @featured_products = @account.products.active.limit(8)
    @categories = @account.product_categories.sorted.limit(6)

    # For development, show which store is being displayed
    flash.now[:notice] = "Viewing store: #{@account.name} (#{@account.subdomain})" if Rails.env.development?
  end

  # Add a development-only route to list all available stores
  def index
    redirect_to root_path and return unless Rails.env.development?

    @accounts = Account.where(active: true)

    if @accounts.empty?
      redirect_to root_path, alert: "No active stores found. Please create an account with an active store."
    end
  end
end