class Address < ApplicationRecord
  # Constants
  ADDRESS_TYPES = %w[shipping billing].freeze
  
  # Validations
  validates :address_type, presence: true, inclusion: { in: ADDRESS_TYPES }
  validates :address1, :city, :country, :zip, presence: true
  
  # Associations
  belongs_to :customer
  
  # Callbacks
  before_save :ensure_only_one_default, if: -> { default? && default_changed? }
  
  # Methods
  def to_h
    {
      'first_name' => first_name,
      'last_name' => last_name,
      'company' => company,
      'address1' => address1,
      'address2' => address2,
      'city' => city,
      'province' => province,
      'country' => country,
      'zip' => zip,
      'phone' => phone
    }
  end
  
  def full_address
    [address1, address2, city, province, country, zip].compact.join(', ')
  end
  
  private
  
  def ensure_only_one_default
    customer.addresses.where.not(id: id).where(address_type: address_type, default: true).update_all(default: false)
  end
end