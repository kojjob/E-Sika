class ProductCategory < ApplicationRecord
  # FriendlyID for SEO-friendly URLs
  extend FriendlyId
  friendly_id :name, use: [:slugged, :history, :scoped], scope: :account_id
  
  # Validations
  validates :name, :slug, presence: true
  validates :slug, uniqueness: { scope: :account_id }
  
  # Associations
  belongs_to :account
  has_many :product_category_products, dependent: :destroy
  has_many :products, through: :product_category_products
  
  # Callbacks
  before_validation :set_slug, if: :should_generate_new_friendly_id?
  after_save :update_seo_slug, if: :saved_change_to_slug?
  
  # Scopes
  scope :sorted, -> { order(position: :asc, name: :asc) }
  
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
    meta_description.presence || description.to_s.truncate(160) if description.present?
  end
  
  def seo_keywords
    meta_keywords.presence || [name, products.pluck(:name).first(5)].flatten.compact.join(', ')
  end
  
  private
  
  def set_slug
    # FriendlyID handles slug generation now
  end
  
  def update_seo_slug
    # Keep seo_slug in sync with slug for historical URLs
    update_column(:seo_slug, slug) if seo_slug != slug
  end
end