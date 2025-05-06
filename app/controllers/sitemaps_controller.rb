class SitemapsController < ApplicationController
  layout false
  
  def show
    # Find the account by subdomain
    @account = Account.find_by(subdomain: params[:subdomain])
    
    if @account.nil?
      render plain: "Account not found", status: :not_found
      return
    end
    
    # Find the storefront
    @storefront = @account.storefronts.first
    
    if @storefront.nil?
      render plain: "Storefront not found", status: :not_found
      return
    end
    
    # Get all published products
    @products = @account.products.where(published: true)
    
    # Get all product categories
    @categories = @account.product_categories
    
    # Set the content type
    response.headers["Content-Type"] = "application/xml"
    
    # Set cache headers
    response.headers["Cache-Control"] = "public, max-age=86400" # 24 hours
    
    # Render the sitemap
    render :show
  end
end
