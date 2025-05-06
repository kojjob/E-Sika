class DigitalAsset < ApplicationRecord
  # Validations
  validates :name, presence: true
  validates :download_limit, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :days_accessible, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  
  # Associations
  belongs_to :product
  
  # Active Storage
  has_one_attached :file
  
  # Callbacks
  before_save :set_file_attributes, if: -> { file.attached? && (file.blob.created_at >= Time.current - 1.minute) }
  
  # Methods
  def accessible_until(from_date = nil)
    return nil unless days_accessible
    from_date ||= Time.current
    from_date + days_accessible.days
  end
  
  private
  
  def set_file_attributes
    self.file_type = file.blob.content_type
    self.file_size = file.blob.byte_size
  end
end