class OrderLineItem < ApplicationRecord
  # Constants
  LINE_ITEM_TYPES = %w[product discount shipping tax].freeze
  FULFILLMENT_STATUSES = [nil, 'fulfilled', 'refunded'].freeze
  
  # Validations
  validates :title, :quantity, :price, presence: true
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :line_item_type, inclusion: { in: LINE_ITEM_TYPES }
  validates :fulfillment_status, inclusion: { in: FULFILLMENT_STATUSES }, allow_nil: true
  
  # Associations
  belongs_to :order
  belongs_to :product
  belongs_to :product_variant, optional: true
  has_many :fulfillment_line_items, dependent: :destroy
  has_many :fulfillments, through: :fulfillment_line_items
  
  # Callbacks
  before_save :set_total_amounts
  after_save :update_order_totals
  after_destroy :update_order_totals
  
  # Scopes
  scope :product_items, -> { where(line_item_type: 'product') }
  scope :shipping_items, -> { where(line_item_type: 'shipping') }
  scope :discount_items, -> { where(line_item_type: 'discount') }
  scope :tax_items, -> { where(line_item_type: 'tax') }
  
  # Methods
  def product_item?
    line_item_type == 'product'
  end
  
  def shipping_item?
    line_item_type == 'shipping'
  end
  
  def discount_item?
    line_item_type == 'discount'
  end
  
  def tax_item?
    line_item_type == 'tax'
  end
  
  def fulfilled?
    fulfillment_status == 'fulfilled'
  end
  
  def refunded?
    fulfillment_status == 'refunded'
  end
  
  def fulfillable?
    product_item? && requires_shipping? && !fulfilled? && !refunded?
  end
  
  def total_price
    price * quantity - total_discount
  end
  
  def discount_percentage
    return 0 if price.zero?
    return 0 if compare_at_price.nil? || compare_at_price <= price
    ((compare_at_price - price) / compare_at_price * 100).round
  end
  
  private
  
  def set_total_amounts
    self.total_discount ||= 0
  end
  
  def update_order_totals
    order.save
  end
end