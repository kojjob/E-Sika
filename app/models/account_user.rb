class AccountUser < ApplicationRecord
  # Constants
  ROLES = %w[owner admin member].freeze
  
  # Validations
  validates :role, presence: true, inclusion: { in: ROLES }
  validates :user_id, uniqueness: { scope: :account_id }
  
  # Associations
  belongs_to :account
  belongs_to :user
  
  # Methods
  def owner?
    role == 'owner'
  end
  
  def admin?
    role == 'admin' || role == 'owner'
  end
end