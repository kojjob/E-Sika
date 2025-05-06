class Product < ApplicationRecord
  # Multi-tenancy
  acts_as_tenant :account

  # Soft delete
  include Discardable

  # FriendlyID for SEO-friendly URLs
  extend FriendlyId
  friendly_id :name, use: [:slugged, :history, :scoped], scope: :account_id
  # Constants
  PRODUCT_TYPES = %w[physical digital service affiliate].freeze
  STATUSES = %w[draft active archived].freeze
  WEIGHT_UNITS = %w[kg g lb oz].freeze

  # Validations
  validates :name, :slug, :price, presence: true
  validates :slug, uniqueness: { scope: :account_id }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :compare_at_price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :product_type, inclusion: { in: PRODUCT_TYPES }
  validates :status, inclusion: { in: STATUSES }
  validates :weight_unit, inclusion: { in: WEIGHT_UNITS }
  validates :weight, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :sku, uniqueness: { scope: :account_id }, allow_blank: true

  # Associations
  belongs_to :account
  has_many :product_category_products, dependent: :destroy
  has_many :product_categories, through: :product_category_products
  has_many :product_variants, dependent: :destroy
  has_many :digital_assets, dependent: :destroy
  has_many :product_images, dependent: :destroy
  has_many :order_line_items, dependent: :restrict_with_error

  # Callbacks
  before_validation :set_slug, if: :should_generate_new_friendly_id?
  before_validation :generate_sku, if: -> { sku.blank? }
  after_create :create_default_variant
  after_save :update_seo_slug, if: :saved_change_to_slug?

  # Scopes
  scope :active, -> { where(status: 'active') }
  scope :physical, -> { where(product_type: 'physical') }
  scope :digital, -> { where(product_type: 'digital') }
  scope :service, -> { where(product_type: 'service') }
  scope :affiliate, -> { where(product_type: 'affiliate') }

  # Methods
  def to_param
    slug
  end

  # SEO Methods
  def should_generate_new_friendly_id?
    name_changed? || slug.blank?
  end

  def seo_title
    meta_title.presence || name
  end

  def seo_description
    meta_description.presence || ActionView::Base.full_sanitizer.sanitize(description.to_s).truncate(160) if description.present?
  end

  def seo_keywords
    meta_keywords.presence || [name, product_type, product_categories.map(&:name)].flatten.compact.join(', ')
  end

  def active?
    status == 'active'
  end

  def physical?
    product_type == 'physical'
  end

  def digital?
    product_type == 'digital'
  end

  def service?
    product_type == 'service'
  end

  def affiliate?
    product_type == 'affiliate'
  end

  def inventory_quantity
    product_variants.sum(:inventory_quantity)
  end

  def default_variant
    product_variants.first
  end

  def primary_image
    product_images.first
  end

  def primary_image_url
    return nil unless primary_image.present? && primary_image.image.attached?

    begin
      primary_image.image
    rescue => e
      Rails.logger.error("Error retrieving primary image: #{e.message}")
      nil
    end
  end

  private

  def set_slug
    # FriendlyID handles slug generation now
  end

  def update_seo_slug
    # Keep seo_slug in sync with slug for historical URLs
    update_column(:seo_slug, slug) if seo_slug != slug
  end

  def generate_sku
    # Generate a unique SKU based on product name and a random string
    base = name.parameterize[0..5].upcase # First 6 characters of parameterized name
    random = SecureRandom.alphanumeric(4).upcase # 4 random alphanumeric characters
    timestamp = Time.current.strftime('%H%M') # Current hour and minute

    # Combine the parts to create a unique SKU
    generated_sku = "#{base}-#{random}-#{timestamp}"

    # Ensure the SKU is unique within the account
    while account.products.where(sku: generated_sku).exists?
      random = SecureRandom.alphanumeric(4).upcase
      timestamp = Time.current.strftime('%H%M%S') # Add seconds for more uniqueness
      generated_sku = "#{base}-#{random}-#{timestamp}"
    end

    self.sku = generated_sku
  end

  def create_default_variant
    product_variants.create!(
      name: name,
      price: price,
      compare_at_price: compare_at_price,
      sku: sku,
      barcode: barcode,
      weight: weight,
      taxable: taxable,
      requires_shipping: physical?
    )
  end
end