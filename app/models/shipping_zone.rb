class ShippingZone < ApplicationRecord
  # Validations
  validates :name, presence: true
  
  # Associations
  belongs_to :account
  has_many :shipping_rates, dependent: :destroy
  
  # Methods
  def covers_country?(country_code)
    countries.include?(country_code.to_s.upcase)
  end
  
  def covers_region?(country_code, region_code)
    return false unless covers_country?(country_code)
    return true if regions.empty?
    
    country = country_code.to_s.upcase
    region = region_code.to_s.upcase
    
    regions.any? do |r|
      r['country'] == country && r['region'] == region
    end
  end
end