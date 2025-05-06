class Discount < ApplicationRecord
  # Constants
  DISCOUNT_TYPES = %w[percentage fixed_amount free_shipping].freeze
  
  # Validations
  validates :code, presence: true, uniqueness: { scope: :account_id }
  validates :discount_type, presence: true, inclusion: { in: DISCOUNT_TYPES }
  validates :value, presence: true, numericality: { greater_than: 0 }, if: -> { discount_type != 'free_shipping' }
  validates :value, numericality: { less_than_or_equal_to: 100 }, if: -> { discount_type == 'percentage' }
  validates :minimum_order_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :usage_limit, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :usage_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :dates_are_valid
  
  # Associations
  belongs_to :account
  
  # Callbacks
  before_validation :upcase_code
  
  # Scopes
  scope :active, -> { where(active: true) }
  scope :available, -> { active.where('(starts_at IS NULL OR starts_at <= ?) AND (ends_at IS NULL OR ends_at >= ?)', Time.current, Time.current) }
  
  # Methods
  def available?
    active? && 
      (starts_at.nil? || starts_at <= Time.current) && 
      (ends_at.nil? || ends_at >= Time.current) && 
      (usage_limit.nil? || usage_count < usage_limit)
  end
  
  def used!
    increment!(:usage_count)
  end
  
  def percentage?
    discount_type == 'percentage'
  end
  
  def fixed_amount?
    discount_type == 'fixed_amount'
  end
  
  def free_shipping?
    discount_type == 'free_shipping'
  end
  
  def calculate_discount(subtotal)
    return 0 unless available?
    return 0 if minimum_order_amount.present? && subtotal < minimum_order_amount
    
    case discount_type
    when 'percentage'
      (subtotal * value / 100).round(2)
    when 'fixed_amount'
      [value, subtotal].min
    else
      0
    end
  end
  
  private
  
  def upcase_code
    self.code = code.to_s.upcase
  end
  
  def dates_are_valid
    return if starts_at.nil? || ends_at.nil?
    errors.add(:ends_at, "must be after starts_at") if ends_at < starts_at
  end
end