class Customer < ApplicationRecord
  has_secure_password validations: false
  
  # Validations
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :email, uniqueness: { scope: :account_id }
  validates :password, length: { minimum: 8 }, if: -> { password.present? }
  
  # Associations
  belongs_to :account
  has_many :addresses, dependent: :destroy
  has_many :orders, dependent: :nullify
  
  # Methods
  def full_name
    return email if first_name.blank? && last_name.blank?
    [first_name, last_name].compact.join(' ')
  end
  
  def default_shipping_address
    addresses.find_by(address_type: 'shipping', default: true) || addresses.find_by(address_type: 'shipping') || addresses.first
  end
  
  def default_billing_address
    addresses.find_by(address_type: 'billing', default: true) || addresses.find_by(address_type: 'billing') || default_shipping_address
  end
  
  def update_order_stats
    update(
      last_order_at: orders.order(created_at: :desc).first&.created_at,
      orders_count: orders.count,
      total_spent: orders.where(financial_status: 'paid').sum(:total_price)
    )
  end
end