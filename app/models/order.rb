class Order < ApplicationRecord
  # Constants
  STATUSES = %w[pending paid fulfilled refunded cancelled].freeze
  FINANCIAL_STATUSES = %w[pending authorized paid partially_paid refunded].freeze
  FULFILLMENT_STATUSES = [nil, 'fulfilled', 'partially_fulfilled'].freeze
  
  # Validations
  validates :order_number, presence: true, uniqueness: true
  validates :status, inclusion: { in: STATUSES }
  validates :financial_status, inclusion: { in: FINANCIAL_STATUSES }
  validates :fulfillment_status, inclusion: { in: FULFILLMENT_STATUSES }, allow_nil: true
  
  # Associations
  belongs_to :account
  belongs_to :customer
  has_many :order_line_items, dependent: :destroy
  has_many :fulfillments, dependent: :destroy
  
  # Callbacks
  before_validation :set_order_number, on: :create
  before_save :calculate_totals
  after_save :update_customer_stats, if: -> { saved_change_to_financial_status? }
  
  # Scopes
  scope :pending, -> { where(status: 'pending') }
  scope :paid, -> { where(status: 'paid') }
  scope :fulfilled, -> { where(status: 'fulfilled') }
  scope :refunded, -> { where(status: 'refunded') }
  scope :cancelled, -> { where(status: 'cancelled') }
  
  # Methods
  def pending?
    status == 'pending'
  end
  
  def paid?
    status == 'paid'
  end
  
  def fulfilled?
    status == 'fulfilled'
  end
  
  def refunded?
    status == 'refunded'
  end
  
  def cancelled?
    status == 'cancelled'
  end
  
  def update_fulfillment_status
    total_items = order_line_items.sum(:quantity)
    fulfilled_items = order_line_items.where(fulfillment_status: 'fulfilled').sum(:quantity)
    
    new_status = if fulfilled_items.zero?
                  nil
                elsif fulfilled_items < total_items
                  'partially_fulfilled'
                else
                  'fulfilled'
                end
    
    update(fulfillment_status: new_status)
    update(status: 'fulfilled') if new_status == 'fulfilled' && paid?
  end
  
  def cancel!(reason = nil)
    update(status: 'cancelled', cancelled_at: Time.current, cancel_reason: reason)
  end
  
  private
  
  def set_order_number
    return if order_number.present?
    
    loop do
      self.order_number = "##{SecureRandom.hex(4).upcase}"
      break unless Order.exists?(order_number: order_number)
    end
  end
  
  def calculate_totals
    return if order_line_items.empty?
    
    self.subtotal_price = order_line_items.sum('price * quantity')
    self.total_tax = order_line_items.sum('price * quantity * tax_rate')
    self.total_discounts = order_line_items.sum(:total_discount)
    
    self.shipping_price = order_line_items.where(line_item_type: 'shipping').sum('price * quantity')
    
    self.total_price = subtotal_price + shipping_price + total_tax - total_discounts
  end
  
  def update_customer_stats
    customer.update_order_stats
  end
end