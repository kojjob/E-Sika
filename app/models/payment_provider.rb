class PaymentProvider < ApplicationRecord
  # Constants
  PROVIDER_TYPES = %w[stripe paypal manual].freeze
  
  # Validations
  validates :name, :provider_type, presence: true
  validates :provider_type, inclusion: { in: PROVIDER_TYPES }
  
  # Associations
  belongs_to :account
  
  # Methods
  def stripe?
    provider_type == 'stripe'
  end
  
  def paypal?
    provider_type == 'paypal'
  end
  
  def manual?
    provider_type == 'manual'
  end
  
  def credentials_for(key, default = nil)
    credentials.dig(key.to_s) || default
  end
end