class Fulfillment < ApplicationRecord
  # Constants
  STATUSES = %w[pending fulfilled cancelled].freeze
  
  # Validations
  validates :status, presence: true, inclusion: { in: STATUSES }
  
  # Associations
  belongs_to :order
  has_many :fulfillment_line_items, dependent: :destroy
  has_many :order_line_items, through: :fulfillment_line_items
  
  # Callbacks
  after_save :update_order_line_items_status, if: -> { saved_change_to_status? }
  after_save :update_order_fulfillment_status, if: -> { saved_change_to_status? }
  
  # Methods
  def pending?
    status == 'pending'
  end
  
  def fulfilled?
    status == 'fulfilled'
  end
  
  def cancelled?
    status == 'cancelled'
  end
  
  def complete!
    update(status: 'fulfilled', shipped_at: Time.current)
  end
  
  def cancel!
    update(status: 'cancelled')
  end
  
  private
  
  def update_order_line_items_status
    new_status = fulfilled? ? 'fulfilled' : nil
    
    fulfillment_line_items.each do |line_item|
      line_item.order_line_item.update(fulfillment_status: new_status)
    end
  end
  
  def update_order_fulfillment_status
    order.update_fulfillment_status
  end
end