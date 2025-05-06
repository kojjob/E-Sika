class Cart < ApplicationRecord
  # Associations
  belongs_to :account
  belongs_to :customer, optional: true
  belongs_to :discount, optional: true
  has_many :line_items, dependent: :destroy

  # Calculate cart subtotal (before discounts, shipping, taxes)
  def subtotal
    line_items.sum(&:total)
  end

  # Calculate discount amount
  def discount_amount
    return 0 unless discount

    case discount.discount_type
    when 'percentage'
      (subtotal * (discount.value / 100.0)).round(2)
    when 'fixed_amount'
      [discount.value, subtotal].min # Don't discount more than the subtotal
    when 'free_shipping'
      0 # Handled separately in shipping calculation
    else
      0
    end
  end

  # Calculate tax amount
  def tax
    tax_rate = 0.08 # Default tax rate; ideally this would be based on shipping address
    (subtotal - discount_amount) * tax_rate
  end

  # Calculate shipping cost
  def shipping_cost
    return 0 if line_items.empty?
    return 0 if discount&.discount_type == 'free_shipping'

    # Default shipping cost - would normally be calculated based on weight, location, etc.
    shipping_items = line_items.select { |item| item.product.requires_shipping? }
    shipping_items.any? ? 5.99 : 0
  end

  # Calculate total price
  def total
    subtotal - discount_amount + tax
  end

  # Count total items in cart
  def total_items
    line_items.sum(&:quantity)
  end

  # Check if cart has physical items requiring shipping
  def has_physical_items?
    line_items.any? { |item| item.product.physical? }
  end

  # Check if cart has digital items
  def has_digital_items?
    line_items.any? { |item| item.product.digital? }
  end

  # Check if cart is empty
  def empty?
    line_items.empty?
  end

  # Check if cart qualifies for free shipping
  def qualifies_for_free_shipping?
    subtotal >= 75 # Free shipping threshold
  end

  # Check if discount is valid for this cart
  def valid_for_discount?(discount)
    return false unless discount
    return false unless discount.active?

    # Check minimum order amount
    if discount.minimum_order_amount.present? && subtotal < discount.minimum_order_amount
      return false
    end

    # Check usage limit
    if discount.usage_limit.present? && discount.usage_count >= discount.usage_limit
      return false
    end

    # Check date range
    if discount.starts_at.present? && Time.current < discount.starts_at
      return false
    end

    if discount.ends_at.present? && Time.current > discount.ends_at
      return false
    end

    true
  end
end