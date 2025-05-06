class ProductImage < ApplicationRecord
  # Multi-tenancy
  acts_as_tenant :account

  # Validations
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :acceptable_image

  # Associations
  belongs_to :account
  belongs_to :product
  has_one_attached :image

  # Scopes
  default_scope { order(position: :asc) }

  # Callbacks
  before_validation :set_default_position, on: :create

  private

  def set_default_position
    return if position.present?

    max_position = product.product_images.maximum(:position) || -1
    self.position = max_position + 1
  end

  def acceptable_image
    return unless image.attached?

    begin
      # Validate content type
      unless image.content_type.in?(%w[image/jpeg image/png image/webp])
        errors.add(:image, 'must be a JPEG, PNG, or WebP')
      end

      # Validate file size
      if image.blob.byte_size > 10.megabytes
        errors.add(:image, 'is too large (maximum is 10MB)')
      end
    rescue => e
      # If there's an error accessing the image properties, add a generic error
      errors.add(:image, "could not be validated: #{e.message}")
    end
  end
end