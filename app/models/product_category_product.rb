class ProductCategoryProduct < ApplicationRecord
  # Validations
  validates :product_id, uniqueness: { scope: :product_category_id }
  
  # Associations
  belongs_to :product_category
  belongs_to :product
  
  # Scopes
  scope :sorted, -> { order(position: :asc) }
end