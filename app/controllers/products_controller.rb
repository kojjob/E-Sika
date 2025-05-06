class ProductsController < ApplicationController
  before_action :find_account_and_storefront
  before_action :set_product, only: [:show]

  rescue_from ActiveRecord::RecordNotFound, with: :handle_record_not_found

  def index
    @pagy, @products = pagy(@account.products.active.order(created_at: :desc), items: 24)

    # Set SEO meta tags for products listing
    @page_title = 'Products'
    @page_description = "Browse #{@account.name}'s collection of quality products and services."
    @page_keywords = "shop, products, #{@account.name}, e-commerce"
  end

  def show
    # Set product-specific meta tags
    @page_title = @product.name
    @page_description = meta_description_for_product
    @page_keywords = meta_keywords_for_product

    # Get related products
    @related_products = Product.active
                              .where.not(id: @product.id)
                              .where(product_type: @product.product_type)
                              .or(Product.active.where(product_category_id: @product.product_category_id))
                              .limit(4)
  end

  def category
    @category = ProductCategory.find_by!(slug: params[:id])
    @pagy, @products = pagy(@category.products.active.order(created_at: :desc), items: 24)

    # Set SEO meta tags for category
    @page_title = @category.name
    @page_description = @category.description.present? ? truncate_description(@category.description) : "Browse #{@category.name} products at #{@account.name}."
    @page_keywords = "#{@category.name}, shop, products, #{@account.name}"

    render :index
  end

  def search
    @query = params[:q].to_s.strip
    @pagy, @products = pagy(@account.products.active.where("name ILIKE ? OR description ILIKE ?", "%#{@query}%", "%#{@query}%").order(created_at: :desc), items: 24)

    # Set SEO meta tags for search results
    @page_title = "Search results for '#{@query}'"
    @page_description = "Browse search results for '#{@query}' at #{@account.name}."

    render :index
  end

  private

  def find_account_and_storefront
    @account = Account.find_by!(subdomain: params[:subdomain])
    @storefront = @account.storefronts.first

    # Set current tenant for acts_as_tenant
    ActsAsTenant.current_tenant = @account
  end

  def set_product
    # First try to find the product by slug
    @product = @account.products.where(status: 'active').find_by(slug: params[:id])

    # If not found by slug, try to find by ID if the ID appears to be numeric
    if @product.nil? && params[:id].to_s.match?(/\A\d+\z/)
      @product = @account.products.where(status: 'active').find_by(id: params[:id])
    end

    # If still not found, raise a RecordNotFound error
    raise ActiveRecord::RecordNotFound, "Couldn't find active product with slug or ID '#{params[:id]}'" if @product.nil?
  end

  def meta_description_for_product
    if @product.meta_description.present?
      @product.meta_description
    elsif @product.description.present?
      truncate_description(@product.description)
    else
      "Buy #{@product.name} from #{@account.name}. #{@product.price}."
    end
  end

  def meta_keywords_for_product
    if @product.meta_keywords.present?
      @product.meta_keywords
    else
      [@product.name, @product.product_type, @product.product_categories.map(&:name)].flatten.compact.join(', ')
    end
  end

  def truncate_description(text)
    ActionView::Base.full_sanitizer.sanitize(text.to_s).truncate(160)
  end

  def handle_record_not_found(exception)
    Rails.logger.error("Product not found: #{exception.message}")
    flash[:alert] = "Sorry, the product you're looking for could not be found."
    redirect_to products_path(subdomain: params[:subdomain])
  end
end
