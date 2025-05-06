class FulfillmentLineItem < ApplicationRecord
  # Validations
  validates :quantity, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validate :quantity_within_order_line_item_limit
  
  # Associations
  belongs_to :fulfillment
  belongs_to :order_line_item
  
  private
  
  def quantity_within_order_line_item_limit
    return if !quantity_changed? || order_line_item.nil?
    
    fulfilled_quantity = order_line_item.fulfillment_line_items.where.not(id: id).sum(:quantity)
    max_allowed = order_line_item.quantity - fulfilled_quantity
    
    if quantity > max_allowed
      errors.add(:quantity, "exceeds available quantity (#{max_allowed})")
    end
  end
end