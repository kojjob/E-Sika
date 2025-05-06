class ShippingRate < ApplicationRecord
  # Validations
  validates :name, :price, presence: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :min_order_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :max_order_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :free_shipping_threshold, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  
  # Associations
  belongs_to :shipping_zone
  
  # Methods
  def applicable_for_order?(subtotal)
    return false if min_order_amount.present? && subtotal < min_order_amount
    return false if max_order_amount.present? && subtotal > max_order_amount
    true
  end
  
  def calculate_price(subtotal)
    return 0 if free_shipping_threshold.present? && subtotal >= free_shipping_threshold
    price
  end
end