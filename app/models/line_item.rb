class LineItem < ApplicationRecord
  # Associations
  belongs_to :cart
  belongs_to :product
  belongs_to :product_variant, optional: true
  
  # Validations
  validates :quantity, presence: true, numericality: { greater_than: 0, only_integer: true }
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  
  # Callbacks
  before_save :set_price_from_variant
  
  # Calculate total price for this line item
  def total
    price * quantity
  end
  
  # Get the name (either variant name or product name)
  def name
    if product_variant && product_variant.name.present?
      product_variant.name
    else
      product.name
    end
  end
  
  # For convenience, let's alias variant
  def variant
    product_variant
  end
  
  private
  
  # Set price from the variant if not manually set
  def set_price_from_variant
    self.price = product_variant.price if product_variant && price.blank?
  end
end