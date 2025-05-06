class ProductVariant < ApplicationRecord
  # Validations
  validates :inventory_quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :compare_at_price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :sku, uniqueness: { scope: :product_id }, allow_blank: true
  validates :inventory_policy, inclusion: { in: %w[deny continue] }
  
  # Associations
  belongs_to :product
  has_many :order_line_items
  
  # Methods
  def inventory_available?
    !requires_shipping || inventory_policy == 'continue' || inventory_quantity > 0
  end
  
  def display_name
    name.presence || product.name
  end
  
  def display_price
    price.presence || product.price
  end
end